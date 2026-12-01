package com.foodinventory.receiving;

import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.util.unit.DataSize;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Service
public class AttachmentService {

	private static final Logger LOGGER = LoggerFactory.getLogger(AttachmentService.class);

	private final AttachmentPersistenceService persistenceService;
	private final AttachmentStorageCleanupService cleanupService;
	private final GoodsReceiptItemRepository itemRepository;
	private final UserRepository userRepository;
	private final StorageService storageService;
	private final long maximumFileSize;
	private final long maximumImagePixels;

	public AttachmentService(
			AttachmentPersistenceService persistenceService,
			AttachmentStorageCleanupService cleanupService,
			GoodsReceiptItemRepository itemRepository,
			UserRepository userRepository,
			StorageService storageService,
			@Value("${app.storage.max-file-size:10MB}") DataSize maximumFileSize,
			@Value("${app.storage.max-image-pixels:40000000}") long maximumImagePixels) {
		this.persistenceService = persistenceService;
		this.cleanupService = cleanupService;
		this.itemRepository = itemRepository;
		this.userRepository = userRepository;
		this.storageService = storageService;
		this.maximumFileSize = maximumFileSize.toBytes();
		this.maximumImagePixels = maximumImagePixels;
	}

	public AttachmentResponse upload(
			UUID itemId,
			MultipartFile file,
			UUID uploaderId,
			boolean administrator,
			boolean receiver,
			boolean qualityInspector) {
		GoodsReceiptItem item = itemRepository.findWithReceiptById(itemId)
				.orElseThrow(ReceiptItemNotFoundException::new);
		User uploader = userRepository.findWithRolesById(uploaderId)
				.filter(User::isActive)
				.orElseThrow(() -> new InvalidReceiptDataException("Authenticated uploader is no longer active."));
		requireUploadAccess(item, uploaderId, administrator, receiver, qualityInspector);

		ValidatedImage image = validate(file);
		String storageKey = "receipt-items/" + itemId + "/" + UUID.randomUUID() + "." + image.extension();
		UUID operationId = persistenceService.beginUpload(storageKey);

		try {
			storageService.store(storageKey, new ByteArrayInputStream(image.bytes()),
					image.bytes().length, image.contentType());
		} catch (RuntimeException exception) {
			cleanupAfterFailure(operationId, exception);
			throw exception;
		}

		try {
			return persistenceService.completeUpload(storageKey, itemId, uploader.getId(),
					image.filename(), image.contentType(), image.bytes().length);
		} catch (RuntimeException exception) {
			cleanupAfterFailure(operationId, exception);
			throw exception;
		}
	}

	public List<AttachmentResponse> list(UUID itemId) {
		return persistenceService.list(itemId);
	}

	public AttachmentDownload load(UUID attachmentId) {
		return persistenceService.load(attachmentId, storageService);
	}

	public boolean delete(UUID attachmentId, UUID actorId, boolean administrator) {
		AttachmentDeletion deletion = persistenceService.scheduleDeletion(attachmentId, actorId, administrator);
		try {
			cleanupService.cleanup(deletion.operationId());
			return true;
		} catch (RuntimeException exception) {
			LOGGER.warn("Attachment deletion was queued for storage cleanup, operation {}",
					deletion.operationId(), exception);
			return false;
		}
	}

	private void requireUploadAccess(
			GoodsReceiptItem item,
			UUID uploaderId,
			boolean administrator,
			boolean receiver,
			boolean qualityInspector) {
		GoodsReceipt receipt = item.getGoodsReceipt();
		if (!administrator) {
			boolean ownerReceiver = receiver && receipt.getReceivedBy().getId().equals(uploaderId);
			boolean inspectorReviewing = qualityInspector && receipt.getStatus() == ReceiptStatus.PENDING_INSPECTION;
			if (!ownerReceiver && !inspectorReviewing) {
				throw new ReceiptAccessDeniedException();
			}
			if (ownerReceiver && receipt.getStatus() != ReceiptStatus.DRAFT
					&& receipt.getStatus() != ReceiptStatus.PENDING_INSPECTION) {
				throw new InvalidReceiptTransitionException("Attachments can only be added before receipt approval.");
			}
		}
	}

	private ValidatedImage validate(MultipartFile file) {
		if (file == null || file.isEmpty()) {
			throw new InvalidAttachmentException("An image file is required.");
		}
		if (file.getSize() > maximumFileSize) {
			throw new AttachmentTooLargeException();
		}

		String filename = sanitizedFilename(file.getOriginalFilename());
		String extension = extensionOf(filename);
		String expectedContentType = switch (extension) {
			case "png" -> "image/png";
			case "jpg", "jpeg" -> "image/jpeg";
			default -> throw new InvalidAttachmentException("Only PNG and JPEG images are supported.");
		};
		String contentType = file.getContentType();
		if (contentType == null || !expectedContentType.equalsIgnoreCase(contentType.trim())) {
			throw new InvalidAttachmentException("Image MIME type does not match the file extension.");
		}

		try {
			byte[] bytes = file.getBytes();
			validateImageContent(bytes, extension);
			return new ValidatedImage(bytes, filename, expectedContentType,
					extension.equals("jpeg") ? "jpg" : extension);
		} catch (IOException exception) {
			throw new InvalidAttachmentException("Image data could not be read.");
		}
	}

	private void validateImageContent(byte[] bytes, String extension) throws IOException {
		try (ImageInputStream input = ImageIO.createImageInputStream(new ByteArrayInputStream(bytes))) {
			if (input == null) {
				throw new InvalidAttachmentException("File content is not a valid image.");
			}
			Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
			if (!readers.hasNext()) {
				throw new InvalidAttachmentException("File content is not a supported image.");
			}
			ImageReader reader = readers.next();
			try {
				reader.setInput(input, true, true);
				String format = reader.getFormatName().toLowerCase(Locale.ROOT);
				boolean formatMatches = extension.equals("png") ? format.equals("png")
						: format.equals("jpeg") || format.equals("jpg");
				long pixels = (long) reader.getWidth(0) * reader.getHeight(0);
				if (!formatMatches || pixels <= 0 || pixels > maximumImagePixels) {
					throw new InvalidAttachmentException("Image format or dimensions are not allowed.");
				}
			} finally {
				reader.dispose();
			}
		}
	}

	private String sanitizedFilename(String originalFilename) {
		if (originalFilename == null || originalFilename.isBlank()) {
			throw new InvalidAttachmentException("Original filename is required.");
		}
		String basename = originalFilename.replace('\\', '/');
		basename = basename.substring(basename.lastIndexOf('/') + 1)
				.replaceAll("[\\p{Cntrl}]", "_")
				.trim();
		if (basename.isBlank()) {
			throw new InvalidAttachmentException("Original filename is invalid.");
		}
		return basename.length() <= 255 ? basename : basename.substring(basename.length() - 255);
	}

	private String extensionOf(String filename) {
		int dot = filename.lastIndexOf('.');
		if (dot < 0 || dot == filename.length() - 1) {
			throw new InvalidAttachmentException("Image filename must include a supported extension.");
		}
		return filename.substring(dot + 1).toLowerCase(Locale.ROOT);
	}

	private void cleanupAfterFailure(UUID operationId, RuntimeException originalException) {
		try {
			cleanupService.cleanup(operationId);
		} catch (RuntimeException cleanupException) {
			originalException.addSuppressed(cleanupException);
			LOGGER.error("Attachment cleanup remains queued for operation {}", operationId, cleanupException);
		}
	}

	private record ValidatedImage(byte[] bytes, String filename, String contentType, String extension) {
	}
}

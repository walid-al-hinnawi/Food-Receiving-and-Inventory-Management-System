package com.foodinventory.receiving;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class AttachmentPersistenceService {

	private final AttachmentStorageOperationRepository operationRepository;
	private final AttachmentRepository attachmentRepository;
	private final GoodsReceiptItemRepository itemRepository;
	private final UserRepository userRepository;
	private final AttachmentMapper mapper;
	private final AuditLogService auditLogService;

	public AttachmentPersistenceService(
			AttachmentStorageOperationRepository operationRepository,
			AttachmentRepository attachmentRepository,
			GoodsReceiptItemRepository itemRepository,
			UserRepository userRepository,
			AttachmentMapper mapper,
			AuditLogService auditLogService) {
		this.operationRepository = operationRepository;
		this.attachmentRepository = attachmentRepository;
		this.itemRepository = itemRepository;
		this.userRepository = userRepository;
		this.mapper = mapper;
		this.auditLogService = auditLogService;
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public UUID beginUpload(String storageKey) {
		AttachmentStorageOperation operation = operationRepository.saveAndFlush(
				new AttachmentStorageOperation(storageKey, StorageOperationType.UPLOAD_CLEANUP));
		return operation.getId();
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public AttachmentResponse completeUpload(
			String storageKey,
			UUID itemId,
			UUID uploaderId,
			String originalFilename,
			String contentType,
			long sizeBytes) {
		AttachmentStorageOperation operation = operationRepository.findByObjectKey(storageKey)
				.filter(value -> value.getOperation() == StorageOperationType.UPLOAD_CLEANUP)
				.orElseThrow(() -> new IllegalStateException("Attachment upload cleanup journal is missing."));
		GoodsReceiptItem item = itemRepository.findById(itemId).orElseThrow(ReceiptItemNotFoundException::new);
		User uploader = userRepository.findWithRolesById(uploaderId)
				.filter(User::isActive)
				.orElseThrow(() -> new InvalidReceiptDataException("Authenticated uploader is no longer active."));
		Attachment attachment = new Attachment();
		attachment.setGoodsReceiptItem(item);
		attachment.setUploadedBy(uploader);
		attachment.setObjectKey(storageKey);
		attachment.setOriginalFilename(originalFilename);
		attachment.setContentType(contentType);
		attachment.setSizeBytes(sizeBytes);
		attachmentRepository.saveAndFlush(attachment);
		auditLogService.record(uploaderId, "ATTACHMENT_UPLOADED", "Attachment", attachment.getId(),
				null, attachmentAuditValue(attachment), null);
		operationRepository.delete(operation);
		return mapper.toResponse(attachment);
	}

	@Transactional(readOnly = true)
	public List<AttachmentResponse> list(UUID itemId) {
		if (!itemRepository.existsById(itemId)) {
			throw new ReceiptItemNotFoundException();
		}
		return attachmentRepository.findAllByGoodsReceiptItemIdOrderByCreatedAtAsc(itemId).stream()
				.map(mapper::toResponse)
				.toList();
	}

	@Transactional(readOnly = true)
	public AttachmentDownload load(UUID attachmentId, StorageService storageService) {
		Attachment attachment = attachmentRepository.findById(attachmentId)
				.orElseThrow(AttachmentNotFoundException::new);
		return new AttachmentDownload(mapper.toResponse(attachment),
				storageService.load(attachment.getObjectKey()));
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public AttachmentDeletion scheduleDeletion(UUID attachmentId, UUID actorId, boolean administrator) {
		Attachment attachment = attachmentRepository.findById(attachmentId)
				.orElseThrow(AttachmentNotFoundException::new);
		GoodsReceiptItem item = attachment.getGoodsReceiptItem();
		boolean owner = item.getGoodsReceipt().getReceivedBy().getId().equals(actorId);
		if (!administrator && !owner) {
			throw new ReceiptAccessDeniedException();
		}
		if (!administrator && item.getGoodsReceipt().getStatus() != ReceiptStatus.DRAFT
				&& item.getGoodsReceipt().getStatus() != ReceiptStatus.PENDING_INSPECTION) {
			throw new InvalidReceiptTransitionException("Attachments on completed receipts cannot be deleted.");
		}
		AttachmentStorageOperation operation = operationRepository.saveAndFlush(
				new AttachmentStorageOperation(attachment.getObjectKey(), StorageOperationType.DELETE_OBJECT));
		AttachmentDeletion deletion = new AttachmentDeletion(operation.getId(), attachment.getObjectKey());
		auditLogService.record(actorId, "ATTACHMENT_DELETED", "Attachment", attachment.getId(),
				attachmentAuditValue(attachment), null, null);
		attachmentRepository.delete(attachment);
		attachmentRepository.flush();
		return deletion;
	}

	@Transactional(readOnly = true)
	public AttachmentStorageOperation findOperation(UUID id) {
		return operationRepository.findById(id).orElse(null);
	}

	@Transactional(readOnly = true)
	public boolean isObjectReferenced(String storageKey) {
		return attachmentRepository.existsByObjectKey(storageKey);
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void completeOperation(UUID id) {
		operationRepository.deleteById(id);
	}

	@Transactional(readOnly = true)
	public List<AttachmentStorageOperation> staleOperations(java.time.Instant cutoff) {
		return operationRepository.findAllByCreatedAtBeforeOrderByCreatedAtAsc(cutoff);
	}

	private java.util.Map<String, Object> attachmentAuditValue(Attachment attachment) {
		return java.util.Map.of(
				"receiptItemId", attachment.getGoodsReceiptItem().getId(),
				"originalFilename", attachment.getOriginalFilename(),
				"contentType", attachment.getContentType(),
				"sizeBytes", attachment.getSizeBytes());
	}
}

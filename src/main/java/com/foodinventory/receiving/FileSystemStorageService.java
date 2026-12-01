package com.foodinventory.receiving;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

@Service
@ConditionalOnProperty(name = "app.storage.provider", havingValue = "filesystem")
public class FileSystemStorageService implements StorageService {

	private final Path root;

	public FileSystemStorageService(@Value("${app.storage.filesystem.root}") String root) {
		this.root = Path.of(root).toAbsolutePath().normalize();
	}

	@Override
	public void store(String storageKey, InputStream content, long size, String contentType) {
		Path destination = resolve(storageKey);
		try {
			Files.createDirectories(destination.getParent());
			Files.copy(content, destination, StandardCopyOption.REPLACE_EXISTING);
		} catch (IOException exception) {
			throw new StorageUnavailableException("Unable to store the attachment.", exception);
		}
	}

	@Override
	public InputStream load(String storageKey) {
		try {
			return Files.newInputStream(resolve(storageKey));
		} catch (IOException exception) {
			throw new StorageUnavailableException("Unable to retrieve the attachment.", exception);
		}
	}

	@Override
	public void delete(String storageKey) {
		try {
			Files.deleteIfExists(resolve(storageKey));
		} catch (IOException exception) {
			throw new StorageUnavailableException("Unable to remove the attachment from storage.", exception);
		}
	}

	private Path resolve(String storageKey) {
		Path resolved = root.resolve(storageKey.replace('/', java.io.File.separatorChar)).normalize();
		if (!resolved.startsWith(root)) {
			throw new InvalidAttachmentException("Invalid attachment storage key.");
		}
		return resolved;
	}
}

package com.foodinventory.receiving;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

@Service
public class AttachmentStorageCleanupService {

	private static final Logger LOGGER = LoggerFactory.getLogger(AttachmentStorageCleanupService.class);

	private final AttachmentPersistenceService persistenceService;
	private final StorageService storageService;
	private final long cleanupGraceMillis;

	public AttachmentStorageCleanupService(
			AttachmentPersistenceService persistenceService,
			StorageService storageService,
			@Value("${app.storage.cleanup-grace-ms:3600000}") long cleanupGraceMillis) {
		this.persistenceService = persistenceService;
		this.storageService = storageService;
		this.cleanupGraceMillis = cleanupGraceMillis;
	}

	@EventListener(ApplicationReadyEvent.class)
	public void cleanStaleObjectsOnStartup() {
		cleanStaleOperations();
	}

	@Scheduled(fixedDelayString = "${app.storage.cleanup-interval-ms:300000}")
	public void cleanStaleOperations() {
		Instant cutoff = Instant.now().minus(Duration.ofMillis(cleanupGraceMillis));
		for (AttachmentStorageOperation operation : persistenceService.staleOperations(cutoff)) {
			try {
				cleanup(operation.getId());
			} catch (RuntimeException exception) {
				LOGGER.error("Attachment storage cleanup failed for operation {}", operation.getId(), exception);
			}
		}
	}

	public void cleanup(UUID operationId) {
		AttachmentStorageOperation operation = persistenceService.findOperation(operationId);
		if (operation == null) {
			return;
		}
		if (persistenceService.isObjectReferenced(operation.getObjectKey())) {
			persistenceService.completeOperation(operationId);
			return;
		}
		storageService.delete(operation.getObjectKey());
		persistenceService.completeOperation(operationId);
	}
}

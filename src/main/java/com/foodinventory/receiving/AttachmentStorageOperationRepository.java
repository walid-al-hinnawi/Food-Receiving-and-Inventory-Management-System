package com.foodinventory.receiving;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AttachmentStorageOperationRepository
		extends JpaRepository<AttachmentStorageOperation, UUID> {

	Optional<AttachmentStorageOperation> findByObjectKey(String objectKey);

	List<AttachmentStorageOperation> findAllByCreatedAtBeforeOrderByCreatedAtAsc(Instant cutoff);
}

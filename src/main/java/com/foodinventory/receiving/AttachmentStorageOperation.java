package com.foodinventory.receiving;

import com.foodinventory.common.persistence.AuditableEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.util.UUID;

@Entity
@Table(name = "attachment_storage_operations", uniqueConstraints = {
		@UniqueConstraint(name = "uk_attachment_storage_operations_object_key", columnNames = "object_key")
})
public class AttachmentStorageOperation extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "object_key", nullable = false, length = 512)
	private String objectKey;

	@Enumerated(EnumType.STRING)
	@Column(name = "operation", nullable = false, length = 32)
	private StorageOperationType operation;

	protected AttachmentStorageOperation() {
	}

	public AttachmentStorageOperation(String objectKey, StorageOperationType operation) {
		this.objectKey = objectKey;
		this.operation = operation;
	}

	public UUID getId() {
		return id;
	}

	public String getObjectKey() {
		return objectKey;
	}

	public StorageOperationType getOperation() {
		return operation;
	}
}

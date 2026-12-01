package com.foodinventory.audit;

import com.foodinventory.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "audit_logs")
public class AuditLog {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "actor_user_id", updatable = false)
	private User actor;

	@Column(name = "action", nullable = false, length = 120, updatable = false)
	private String action;

	@Column(name = "entity_type", nullable = false, length = 120, updatable = false)
	private String entityType;

	@Column(name = "entity_id", updatable = false)
	private UUID entityId;

	@Column(name = "details", length = 4000, updatable = false)
	private String details;

	@Column(name = "previous_value", length = 4000, updatable = false)
	private String previousValue;

	@Column(name = "new_value", length = 4000, updatable = false)
	private String newValue;

	@Column(name = "reason", length = 1000, updatable = false)
	private String reason;

	@Column(name = "correlation_id", length = 128, updatable = false)
	private String correlationId;

	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	protected AuditLog() {
	}

	AuditLog(
			User actor,
			String action,
			String entityType,
			UUID entityId,
			String previousValue,
			String newValue,
			String reason,
			String correlationId) {
		this.actor = actor;
		this.action = action;
		this.entityType = entityType;
		this.entityId = entityId;
		this.previousValue = previousValue;
		this.newValue = newValue;
		this.reason = reason;
		this.correlationId = correlationId;
	}

	@jakarta.persistence.PrePersist
	protected void onCreate() {
		createdAt = Instant.now();
	}

	@jakarta.persistence.PreUpdate
	protected void onUpdate() {
		throw new IllegalStateException("Audit records are append-only.");
	}

	@jakarta.persistence.PreRemove
	protected void onRemove() {
		throw new IllegalStateException("Audit records are append-only.");
	}

	public UUID getId() {
		return id;
	}

	public User getActor() {
		return actor;
	}

	public String getAction() {
		return action;
	}

	public String getEntityType() {
		return entityType;
	}

	public UUID getEntityId() {
		return entityId;
	}

	public String getDetails() {
		return details;
	}

	public String getPreviousValue() {
		return previousValue;
	}

	public String getNewValue() {
		return newValue;
	}

	public String getReason() {
		return reason;
	}

	public String getCorrelationId() {
		return correlationId;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}
}

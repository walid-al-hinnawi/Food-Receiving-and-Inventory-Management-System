package com.foodinventory.audit;

import com.fasterxml.jackson.databind.JsonNode;

import java.time.Instant;
import java.util.UUID;

public record AuditLogResponse(
		UUID id,
		UUID userId,
		String username,
		String userDisplayName,
		String action,
		String entityType,
		UUID entityId,
		JsonNode previousValue,
		JsonNode newValue,
		String reason,
		String correlationId,
		Instant timestamp) {
}

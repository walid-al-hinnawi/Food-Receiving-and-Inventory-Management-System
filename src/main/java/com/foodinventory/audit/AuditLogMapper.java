package com.foodinventory.audit;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
public class AuditLogMapper {

	private final ObjectMapper objectMapper;

	public AuditLogMapper(ObjectMapper objectMapper) {
		this.objectMapper = objectMapper;
	}

	public AuditLogResponse toResponse(AuditLog auditLog) {
		return new AuditLogResponse(
				auditLog.getId(),
				auditLog.getActor() == null ? null : auditLog.getActor().getId(),
				auditLog.getActor() == null ? null : auditLog.getActor().getEmail(),
				auditLog.getActor() == null ? null : auditLog.getActor().getDisplayName(),
				auditLog.getAction(),
				auditLog.getEntityType(),
				auditLog.getEntityId(),
				readValue(auditLog.getPreviousValue()),
				readValue(auditLog.getNewValue()),
				auditLog.getReason(),
				auditLog.getCorrelationId(),
				auditLog.getCreatedAt());
	}

	private JsonNode readValue(String value) {
		if (value == null) {
			return null;
		}
		try {
			return objectMapper.readTree(value);
		} catch (IOException exception) {
			throw new IllegalStateException("Stored audit value is not valid JSON.", exception);
		}
	}
}

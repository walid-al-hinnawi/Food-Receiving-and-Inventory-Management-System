package com.foodinventory.audit;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Iterator;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
public class AuditLogService {

	private static final Set<String> SORT_FIELDS = Set.of("createdAt", "action", "entityType", "entityId");

	private final AuditLogRepository auditLogRepository;
	private final UserRepository userRepository;
	private final AuditLogMapper mapper;
	private final ObjectMapper objectMapper;

	public AuditLogService(
			AuditLogRepository auditLogRepository,
			UserRepository userRepository,
			AuditLogMapper mapper,
			ObjectMapper objectMapper) {
		this.auditLogRepository = auditLogRepository;
		this.userRepository = userRepository;
		this.mapper = mapper;
		this.objectMapper = objectMapper;
	}

	@Transactional
	public void record(
			UUID actorId,
			String action,
			String entityType,
			UUID entityId,
			Object previousValue,
			Object newValue,
			String reason) {
		User actor = actorId == null ? null : userRepository.findById(actorId)
				.orElseThrow(() -> new IllegalStateException("Audit actor no longer exists."));
		String safeAction = required(action, "action");
		String safeEntityType = required(entityType, "entityType");
		auditLogRepository.save(new AuditLog(
				actor,
				safeAction,
				safeEntityType,
				entityId,
				serializeSanitized(previousValue),
				serializeSanitized(newValue),
				normalizeReason(reason),
				CorrelationIdContext.current()));
	}

	@Transactional(readOnly = true)
	public PageResponse<AuditLogResponse> search(
			UUID userId,
			String action,
			String entityType,
			UUID entityId,
			LocalDate from,
			LocalDate to,
			Pageable pageable) {
		validate(from, to, pageable);
		Instant fromInclusive = from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant();
		Instant toExclusive = to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant();
		Page<AuditLogResponse> result = auditLogRepository.findAll(
						AuditLogSpecification.filters(userId, action, entityType, entityId, fromInclusive, toExclusive),
						pageable)
				.map(mapper::toResponse);
		return PageResponse.from(result);
	}

	@Transactional(readOnly = true)
	public AuditLogResponse get(UUID id) {
		return auditLogRepository.findById(id)
				.map(mapper::toResponse)
				.orElseThrow(AuditLogNotFoundException::new);
	}

	private void validate(LocalDate from, LocalDate to, Pageable pageable) {
		if (from != null && to != null && from.isAfter(to)) {
			throw new InvalidCatalogQueryException("The from date must be on or before the to date.");
		}
		if (pageable.getPageSize() > 100) {
			throw new InvalidCatalogQueryException("Page size cannot exceed 100.");
		}
		if (pageable.getSort().stream().anyMatch(order -> !SORT_FIELDS.contains(order.getProperty()))) {
			throw new InvalidCatalogQueryException("Unsupported audit-log sort field.");
		}
	}

	private String serializeSanitized(Object value) {
		if (value == null) {
			return null;
		}
		JsonNode sanitized = objectMapper.valueToTree(value);
		removeSensitiveFields(sanitized);
		try {
			String json = objectMapper.writeValueAsString(sanitized);
			if (json.length() > 4000) {
				throw new InvalidCatalogQueryException("Audit data exceeds the maximum supported size.");
			}
			return json;
		} catch (JsonProcessingException exception) {
			throw new IllegalStateException("Unable to serialize audit data.", exception);
		}
	}

	private void removeSensitiveFields(JsonNode node) {
		if (node.isObject()) {
			Iterator<String> fields = node.fieldNames();
			java.util.List<String> remove = new java.util.ArrayList<>();
			while (fields.hasNext()) {
				String field = fields.next();
				String normalized = field.toLowerCase(Locale.ROOT);
				if (normalized.contains("password") || normalized.contains("token")
						|| normalized.contains("secret") || normalized.contains("credential")
						|| normalized.contains("authorization")) {
					remove.add(field);
				} else {
					removeSensitiveFields(node.get(field));
				}
			}
			remove.forEach(((com.fasterxml.jackson.databind.node.ObjectNode) node)::remove);
		} else if (node.isArray()) {
			node.forEach(this::removeSensitiveFields);
		}
	}

	private String normalizeReason(String reason) {
		if (reason == null || reason.isBlank()) {
			return null;
		}
		String value = reason.trim()
				.replaceAll("(?i)bearer\\s+[A-Za-z0-9._~-]+", "[REDACTED]")
				.replaceAll("(?i)(password|token|secret|authorization)\\s*[:=]\\s*[^\\s,;]+", "$1=[REDACTED]");
		return value.length() <= 1000 ? value : value.substring(0, 1000);
	}

	private String required(String value, String field) {
		if (value == null || value.isBlank() || value.length() > 120) {
			throw new IllegalArgumentException("Audit " + field + " is required and must be at most 120 characters.");
		}
		return value;
	}
}

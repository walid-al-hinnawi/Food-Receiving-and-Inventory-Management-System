package com.foodinventory.audit;

import org.springframework.data.jpa.domain.Specification;

import java.time.Instant;
import java.util.UUID;

public final class AuditLogSpecification {

	private AuditLogSpecification() {
	}

	public static Specification<AuditLog> filters(
			UUID userId,
			String action,
			String entityType,
			UUID entityId,
			Instant fromInclusive,
			Instant toExclusive) {
		return (root, query, builder) -> {
			var predicates = builder.conjunction();
			if (userId != null) {
				predicates = builder.and(predicates, builder.equal(root.get("actor").get("id"), userId));
			}
			if (action != null && !action.isBlank()) {
				predicates = builder.and(predicates,
						builder.equal(builder.lower(root.get("action")), action.trim().toLowerCase()));
			}
			if (entityType != null && !entityType.isBlank()) {
				predicates = builder.and(predicates,
						builder.equal(builder.lower(root.get("entityType")), entityType.trim().toLowerCase()));
			}
			if (entityId != null) {
				predicates = builder.and(predicates, builder.equal(root.get("entityId"), entityId));
			}
			if (fromInclusive != null) {
				predicates = builder.and(predicates, builder.greaterThanOrEqualTo(root.get("createdAt"), fromInclusive));
			}
			if (toExclusive != null) {
				predicates = builder.and(predicates, builder.lessThan(root.get("createdAt"), toExclusive));
			}
			return predicates;
		};
	}
}

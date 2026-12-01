package com.foodinventory.receiving;

import org.springframework.data.jpa.domain.Specification;

import java.time.Instant;
import java.util.UUID;

public final class ReceiptSpecifications {

	private ReceiptSpecifications() {
	}

	public static Specification<GoodsReceipt> filters(
			String receiptNumber,
			Instant fromInclusive,
			Instant toExclusive,
			UUID productId,
			UUID supplierId,
			UUID employeeId,
			ReceiptStatus status) {
		return (root, query, builder) -> {
			var predicates = builder.conjunction();
			if (receiptNumber != null && !receiptNumber.isBlank()) {
				predicates = builder.and(predicates,
						builder.like(builder.lower(root.get("receiptReference")),
								"%" + receiptNumber.trim().toLowerCase(java.util.Locale.ROOT) + "%"));
			}
			if (fromInclusive != null) {
				predicates = builder.and(predicates, builder.greaterThanOrEqualTo(root.get("receivedAt"), fromInclusive));
			}
			if (toExclusive != null) {
				predicates = builder.and(predicates, builder.lessThan(root.get("receivedAt"), toExclusive));
			}
			if (productId != null) {
				query.distinct(true);
				predicates = builder.and(predicates,
						builder.equal(root.join("items").get("product").get("id"), productId));
			}
			if (supplierId != null) {
				predicates = builder.and(predicates, builder.equal(root.get("supplier").get("id"), supplierId));
			}
			if (employeeId != null) {
				predicates = builder.and(predicates, builder.equal(root.get("receivedBy").get("id"), employeeId));
			}
			if (status != null) {
				predicates = builder.and(predicates, builder.equal(root.get("status"), status));
			}
			return predicates;
		};
	}
}

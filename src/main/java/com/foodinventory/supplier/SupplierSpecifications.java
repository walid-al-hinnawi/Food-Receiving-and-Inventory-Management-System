package com.foodinventory.supplier;

import org.springframework.data.jpa.domain.Specification;

import java.util.Locale;

public final class SupplierSpecifications {

	private SupplierSpecifications() {
	}

	public static Specification<Supplier> filters(String search, Boolean active) {
		return (root, query, builder) -> {
			var predicates = builder.conjunction();
			if (search != null && !search.isBlank()) {
				String pattern = "%" + search.trim().toLowerCase(Locale.ROOT) + "%";
				predicates = builder.and(predicates, builder.or(
						builder.like(builder.lower(root.get("name")), pattern),
						builder.like(builder.lower(root.get("phone")), pattern),
						builder.like(builder.lower(root.get("email")), pattern)));
			}
			if (active != null) {
				predicates = builder.and(predicates, builder.equal(root.get("active"), active));
			}
			return predicates;
		};
	}
}

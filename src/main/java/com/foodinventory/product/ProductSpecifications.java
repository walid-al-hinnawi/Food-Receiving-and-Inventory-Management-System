package com.foodinventory.product;

import org.springframework.data.jpa.domain.Specification;

import java.util.Locale;

public final class ProductSpecifications {

	private ProductSpecifications() {
	}

	public static Specification<Product> filters(String name, String code, Boolean active) {
		return (root, query, builder) -> {
			var predicates = builder.conjunction();
			if (name != null && !name.isBlank()) {
				predicates = builder.and(predicates,
						builder.like(builder.lower(root.get("name")), contains(name)));
			}
			if (code != null && !code.isBlank()) {
				predicates = builder.and(predicates,
						builder.like(builder.lower(root.get("code")), contains(code)));
			}
			if (active != null) {
				predicates = builder.and(predicates, builder.equal(root.get("active"), active));
			}
			return predicates;
		};
	}

	private static String contains(String value) {
		return "%" + value.trim().toLowerCase(Locale.ROOT) + "%";
	}
}

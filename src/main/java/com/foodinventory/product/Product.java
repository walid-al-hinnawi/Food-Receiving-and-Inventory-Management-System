package com.foodinventory.product;

import com.foodinventory.common.persistence.AuditableEntity;
import com.foodinventory.receiving.MeasurementUnit;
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
@Table(name = "products", uniqueConstraints = {
		@UniqueConstraint(name = "uk_products_code", columnNames = "code")
})
public class Product extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "code", nullable = false, length = 64)
	private String code;

	@Column(name = "name", nullable = false, length = 160)
	private String name;

	@Column(name = "description", length = 1000)
	private String description;

	@Enumerated(EnumType.STRING)
	@Column(name = "default_measurement_unit", nullable = false, length = 16)
	private MeasurementUnit defaultMeasurementUnit;

	@Column(name = "category", length = 120)
	private String category;

	@Column(name = "active", nullable = false)
	private boolean active = true;

	public Product() {
	}

	public UUID getId() {
		return id;
	}

	public String getCode() {
		return code;
	}

	public void setCode(String code) {
		this.code = code;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public MeasurementUnit getDefaultMeasurementUnit() {
		return defaultMeasurementUnit;
	}

	public void setDefaultMeasurementUnit(MeasurementUnit defaultMeasurementUnit) {
		this.defaultMeasurementUnit = defaultMeasurementUnit;
	}

	public String getCategory() {
		return category;
	}

	public void setCategory(String category) {
		this.category = category;
	}

	public boolean isActive() {
		return active;
	}

	public void setActive(boolean active) {
		this.active = active;
	}
}

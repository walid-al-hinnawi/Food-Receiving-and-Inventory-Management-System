package com.foodinventory.inventory;

import com.foodinventory.common.persistence.AuditableEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.util.UUID;

@Entity
@Table(name = "warehouses", uniqueConstraints = {
		@UniqueConstraint(name = "uk_warehouses_name", columnNames = "name")
})
public class Warehouse extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "name", nullable = false, length = 120)
	private String name;

	@Column(name = "active", nullable = false)
	private boolean active = true;

	@Column(name = "default_warehouse", nullable = false)
	private boolean defaultWarehouse;

	protected Warehouse() {
	}

	public Warehouse(String name) {
		this.name = name;
	}

	public UUID getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public boolean isActive() {
		return active;
	}

	public void setActive(boolean active) {
		this.active = active;
	}

	public boolean isDefaultWarehouse() {
		return defaultWarehouse;
	}

	public void setDefaultWarehouse(boolean defaultWarehouse) {
		this.defaultWarehouse = defaultWarehouse;
	}
}

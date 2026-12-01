package com.foodinventory.inventory;

import com.foodinventory.common.persistence.AuditableEntity;
import com.foodinventory.product.Product;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.math.BigDecimal;
import java.util.UUID;

@Entity
@Table(name = "warehouse_balances", uniqueConstraints = {
		@UniqueConstraint(name = "uk_warehouse_balance_location_product",
				columnNames = {"warehouse_id", "product_id"})
})
public class WarehouseBalance extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "warehouse_id", nullable = false)
	private Warehouse warehouse;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "product_id", nullable = false)
	private Product product;

	@Column(name = "on_hand", nullable = false, precision = 19, scale = 3)
	private BigDecimal onHand = BigDecimal.ZERO;

	protected WarehouseBalance() {
	}

	public WarehouseBalance(Warehouse warehouse, Product product) {
		this.warehouse = warehouse;
		this.product = product;
	}

	public UUID getId() {
		return id;
	}

	public Warehouse getWarehouse() {
		return warehouse;
	}

	public Product getProduct() {
		return product;
	}

	public BigDecimal getOnHand() {
		return onHand;
	}

	public void setOnHand(BigDecimal onHand) {
		this.onHand = onHand;
	}
}

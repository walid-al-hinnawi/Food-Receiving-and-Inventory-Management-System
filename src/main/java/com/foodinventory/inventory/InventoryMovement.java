package com.foodinventory.inventory;

import com.foodinventory.product.Product;
import com.foodinventory.receiving.GoodsReceipt;
import com.foodinventory.receiving.GoodsReceiptItem;
import com.foodinventory.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "inventory_movements", uniqueConstraints = {
		@UniqueConstraint(name = "uk_inventory_movement_receipt_item", columnNames = "receipt_item_id")
})
public class InventoryMovement {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "warehouse_id", nullable = false)
	private Warehouse warehouse;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "counterparty_warehouse_id")
	private Warehouse counterpartyWarehouse;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "product_id", nullable = false)
	private Product product;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "receipt_id")
	private GoodsReceipt receipt;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "receipt_item_id")
	private GoodsReceiptItem receiptItem;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "performed_by_user_id")
	private User performedBy;

	@Enumerated(EnumType.STRING)
	@Column(name = "movement_type", nullable = false, length = 24)
	private InventoryMovementType type;

	@Column(name = "quantity", nullable = false, precision = 19, scale = 3)
	private BigDecimal quantity;

	@Column(name = "balance_before", nullable = false, precision = 19, scale = 3)
	private BigDecimal balanceBefore;

	@Column(name = "balance_after", nullable = false, precision = 19, scale = 3)
	private BigDecimal balanceAfter;

	@Column(name = "reason", length = 500)
	private String reason;

	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	protected InventoryMovement() {
	}

	public InventoryMovement(Warehouse warehouse, Warehouse counterpartyWarehouse, Product product,
			GoodsReceipt receipt, GoodsReceiptItem receiptItem, User performedBy,
			InventoryMovementType type, BigDecimal quantity, BigDecimal balanceBefore,
			BigDecimal balanceAfter, String reason) {
		this.warehouse = warehouse;
		this.counterpartyWarehouse = counterpartyWarehouse;
		this.product = product;
		this.receipt = receipt;
		this.receiptItem = receiptItem;
		this.performedBy = performedBy;
		this.type = type;
		this.quantity = quantity;
		this.balanceBefore = balanceBefore;
		this.balanceAfter = balanceAfter;
		this.reason = reason;
		this.createdAt = Instant.now();
	}

	public UUID getId() { return id; }
	public Warehouse getWarehouse() { return warehouse; }
	public Warehouse getCounterpartyWarehouse() { return counterpartyWarehouse; }
	public Product getProduct() { return product; }
	public GoodsReceipt getReceipt() { return receipt; }
	public User getPerformedBy() { return performedBy; }
	public InventoryMovementType getType() { return type; }
	public BigDecimal getQuantity() { return quantity; }
	public BigDecimal getBalanceBefore() { return balanceBefore; }
	public BigDecimal getBalanceAfter() { return balanceAfter; }
	public String getReason() { return reason; }
	public Instant getCreatedAt() { return createdAt; }
}

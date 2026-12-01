package com.foodinventory.receiving;

import com.foodinventory.common.persistence.AuditableEntity;
import com.foodinventory.product.Product;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Enumerated;
import jakarta.persistence.EnumType;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "goods_receipt_items")
public class GoodsReceiptItem extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "goods_receipt_id", nullable = false)
	private GoodsReceipt goodsReceipt;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "product_id", nullable = false)
	private Product product;

	@Column(name = "weight", nullable = false, precision = 12, scale = 3)
	private BigDecimal weight;

	@Enumerated(EnumType.STRING)
	@Column(name = "measurement_unit", nullable = false, length = 24)
	private MeasurementUnit measurementUnit;

	@Column(name = "notes", length = 1000)
	private String notes;

	@Enumerated(EnumType.STRING)
	@Column(name = "inspection_status", nullable = false, length = 24)
	private ItemInspectionStatus inspectionStatus = ItemInspectionStatus.PENDING;

	@OneToMany(mappedBy = "goodsReceiptItem", cascade = CascadeType.ALL, orphanRemoval = true)
	private List<QualityInspection> inspections = new ArrayList<>();

	@OneToMany(mappedBy = "goodsReceiptItem", cascade = CascadeType.ALL, orphanRemoval = true)
	private List<Attachment> attachments = new ArrayList<>();

	protected GoodsReceiptItem() {
	}

	public UUID getId() {
		return id;
	}

	public GoodsReceipt getGoodsReceipt() {
		return goodsReceipt;
	}

	public void setGoodsReceipt(GoodsReceipt goodsReceipt) {
		this.goodsReceipt = goodsReceipt;
	}

	public Product getProduct() {
		return product;
	}

	public void setProduct(Product product) {
		this.product = product;
	}

	public BigDecimal getWeight() {
		return weight;
	}

	public void setWeight(BigDecimal weight) {
		this.weight = weight;
	}

	public MeasurementUnit getMeasurementUnit() {
		return measurementUnit;
	}

	public void setMeasurementUnit(MeasurementUnit measurementUnit) {
		this.measurementUnit = measurementUnit;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public ItemInspectionStatus getInspectionStatus() {
		return inspectionStatus;
	}

	public void setInspectionStatus(ItemInspectionStatus inspectionStatus) {
		this.inspectionStatus = inspectionStatus;
	}

	public List<QualityInspection> getInspections() {
		return inspections;
	}

	public List<Attachment> getAttachments() {
		return attachments;
	}
}

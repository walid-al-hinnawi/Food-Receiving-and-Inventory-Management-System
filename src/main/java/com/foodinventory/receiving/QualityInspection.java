package com.foodinventory.receiving;

import com.foodinventory.common.persistence.AuditableEntity;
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

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "quality_inspections")
public class QualityInspection extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "goods_receipt_item_id", nullable = false)
	private GoodsReceiptItem goodsReceiptItem;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "inspected_by_user_id", nullable = false)
	private User inspectedBy;

	@Enumerated(EnumType.STRING)
	@Column(name = "result", nullable = false, length = 32)
	private ItemInspectionStatus result;

	@Enumerated(EnumType.STRING)
	@Column(name = "quantity_verification", nullable = false, length = 24)
	private QuantityVerificationResult quantityVerification;

	@Enumerated(EnumType.STRING)
	@Column(name = "quality_verification", nullable = false, length = 24)
	private QualityVerificationResult qualityVerification;

	@Column(name = "notes", length = 2000)
	private String notes;

	@Column(name = "inspected_at", nullable = false)
	private Instant inspectedAt;

	protected QualityInspection() {
	}

	public UUID getId() {
		return id;
	}

	public GoodsReceiptItem getGoodsReceiptItem() {
		return goodsReceiptItem;
	}

	public void setGoodsReceiptItem(GoodsReceiptItem goodsReceiptItem) {
		this.goodsReceiptItem = goodsReceiptItem;
	}

	public User getInspectedBy() {
		return inspectedBy;
	}

	public void setInspectedBy(User inspectedBy) {
		this.inspectedBy = inspectedBy;
	}

	public ItemInspectionStatus getResult() {
		return result;
	}

	public void setResult(ItemInspectionStatus result) {
		this.result = result;
	}

	public QuantityVerificationResult getQuantityVerification() {
		return quantityVerification;
	}

	public void setQuantityVerification(QuantityVerificationResult quantityVerification) {
		this.quantityVerification = quantityVerification;
	}

	public QualityVerificationResult getQualityVerification() {
		return qualityVerification;
	}

	public void setQualityVerification(QualityVerificationResult qualityVerification) {
		this.qualityVerification = qualityVerification;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Instant getInspectedAt() {
		return inspectedAt;
	}

	public void setInspectedAt(Instant inspectedAt) {
		this.inspectedAt = inspectedAt;
	}
}

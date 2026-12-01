package com.foodinventory.receiving;

import com.foodinventory.common.persistence.AuditableEntity;
import com.foodinventory.user.User;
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

import java.util.UUID;

@Entity
@Table(name = "attachments", uniqueConstraints = {
		@UniqueConstraint(name = "uk_attachments_object_key", columnNames = "object_key")
})
public class Attachment extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "goods_receipt_item_id", nullable = false)
	private GoodsReceiptItem goodsReceiptItem;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "uploaded_by_user_id", nullable = false)
	private User uploadedBy;

	@Column(name = "object_key", nullable = false, length = 512)
	private String objectKey;

	@Column(name = "original_filename", nullable = false, length = 255)
	private String originalFilename;

	@Column(name = "content_type", nullable = false, length = 127)
	private String contentType;

	@Column(name = "size_bytes", nullable = false)
	private long sizeBytes;

	protected Attachment() {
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

	public User getUploadedBy() {
		return uploadedBy;
	}

	public void setUploadedBy(User uploadedBy) {
		this.uploadedBy = uploadedBy;
	}

	public String getObjectKey() {
		return objectKey;
	}

	public void setObjectKey(String objectKey) {
		this.objectKey = objectKey;
	}

	public String getOriginalFilename() {
		return originalFilename;
	}

	public void setOriginalFilename(String originalFilename) {
		this.originalFilename = originalFilename;
	}

	public String getContentType() {
		return contentType;
	}

	public void setContentType(String contentType) {
		this.contentType = contentType;
	}

	public long getSizeBytes() {
		return sizeBytes;
	}

	public void setSizeBytes(long sizeBytes) {
		this.sizeBytes = sizeBytes;
	}
}

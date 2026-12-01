package com.foodinventory.receiving;

import org.springframework.stereotype.Component;

import java.time.ZoneOffset;
import java.util.List;

@Component
public class GoodsReceiptMapper {

	public GoodsReceiptResponse toResponse(GoodsReceipt receipt) {
		return new GoodsReceiptResponse(
				receipt.getId(),
				receipt.getReceiptReference(),
				receipt.getReceivedAt().atZone(ZoneOffset.UTC).toLocalDate(),
				receipt.getSupplier() == null ? null : receipt.getSupplier().getId(),
				receipt.getSupplier() == null ? null : receipt.getSupplier().getName(),
				receipt.getReceivedBy().getId(),
				receipt.getReceivedBy().getDisplayName(),
				receipt.getStatus(),
				receipt.getNotes(),
				receipt.getItems().stream().map(this::toItemResponse).toList(),
				receipt.getCreatedAt(),
				receipt.getUpdatedAt());
	}

	public GoodsReceiptSummaryResponse toSummary(GoodsReceipt receipt) {
		return new GoodsReceiptSummaryResponse(
				receipt.getId(),
				receipt.getReceiptReference(),
				receipt.getReceivedAt().atZone(ZoneOffset.UTC).toLocalDate(),
				receipt.getSupplier() == null ? null : receipt.getSupplier().getId(),
				receipt.getSupplier() == null ? null : receipt.getSupplier().getName(),
				receipt.getReceivedBy().getId(),
				receipt.getReceivedBy().getDisplayName(),
				receipt.getStatus(),
				receipt.getItems().size(),
				receipt.getCreatedAt(),
				receipt.getUpdatedAt());
	}

	private GoodsReceiptItemResponse toItemResponse(GoodsReceiptItem item) {
		return new GoodsReceiptItemResponse(
				item.getId(),
				item.getProduct().getId(),
				item.getProduct().getCode(),
				item.getProduct().getName(),
				item.getWeight(),
				item.getMeasurementUnit(),
				item.getNotes(),
				item.getInspectionStatus());
	}

	public void updateItems(GoodsReceipt receipt, List<ReceiptItemRequest> requests,
			java.util.Map<java.util.UUID, com.foodinventory.product.Product> products) {
		receipt.getItems().clear();
		for (ReceiptItemRequest request : requests) {
			GoodsReceiptItem item = new GoodsReceiptItem();
			item.setGoodsReceipt(receipt);
			item.setProduct(products.get(request.productId()));
			item.setWeight(request.weight());
			item.setMeasurementUnit(request.measurementUnit());
			item.setNotes(request.notes() == null || request.notes().isBlank() ? null : request.notes().trim());
			item.setInspectionStatus(ItemInspectionStatus.PENDING);
			receipt.getItems().add(item);
		}
	}
}

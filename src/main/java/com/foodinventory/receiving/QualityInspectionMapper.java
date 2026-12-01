package com.foodinventory.receiving;

import org.springframework.stereotype.Component;

@Component
public class QualityInspectionMapper {

	public QualityInspectionResponse toResponse(QualityInspection inspection) {
		return new QualityInspectionResponse(
				inspection.getId(),
				inspection.getGoodsReceiptItem().getId(),
				inspection.getResult(),
				inspection.getQuantityVerification(),
				inspection.getQualityVerification(),
				inspection.getInspectedBy().getId(),
				inspection.getInspectedBy().getDisplayName(),
				inspection.getInspectedAt(),
				inspection.getNotes());
	}

	public PendingInspectionResponse toPendingResponse(GoodsReceiptItem item) {
		GoodsReceipt receipt = item.getGoodsReceipt();
		return new PendingInspectionResponse(
				receipt.getId(),
				receipt.getReceiptReference(),
				receipt.getReceivedAt(),
				item.getId(),
				item.getProduct().getId(),
				item.getProduct().getCode(),
				item.getProduct().getName(),
				item.getWeight(),
				item.getMeasurementUnit(),
				item.getInspectionStatus(),
				item.getInspections().size());
	}
}

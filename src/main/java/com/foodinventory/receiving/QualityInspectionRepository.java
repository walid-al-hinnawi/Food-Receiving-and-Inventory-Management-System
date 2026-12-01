package com.foodinventory.receiving;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface QualityInspectionRepository extends JpaRepository<QualityInspection, UUID> {

	List<QualityInspection> findAllByGoodsReceiptItemIdOrderByInspectedAtAscIdAsc(UUID goodsReceiptItemId);
}

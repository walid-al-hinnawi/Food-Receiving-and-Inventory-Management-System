package com.foodinventory.receiving;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.jpa.repository.EntityGraph;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface GoodsReceiptItemRepository extends JpaRepository<GoodsReceiptItem, UUID> {

	List<GoodsReceiptItem> findAllByGoodsReceiptId(UUID goodsReceiptId);

	boolean existsByProductId(UUID productId);

	@EntityGraph(attributePaths = {"goodsReceipt", "goodsReceipt.receivedBy"})
	@Query("select item from GoodsReceiptItem item where item.id = :id")
	Optional<GoodsReceiptItem> findWithReceiptById(@Param("id") UUID id);

	@Query("""
			select item from GoodsReceiptItem item
			where item.goodsReceipt.status = :receiptStatus
			  and item.inspectionStatus in :inspectionStatuses
			""")
	Page<GoodsReceiptItem> findPendingInspections(
			@Param("receiptStatus") ReceiptStatus receiptStatus,
			@Param("inspectionStatuses") List<ItemInspectionStatus> inspectionStatuses,
			Pageable pageable);
}

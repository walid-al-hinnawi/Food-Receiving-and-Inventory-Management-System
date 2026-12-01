package com.foodinventory.inventory;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface InventoryMovementRepository extends JpaRepository<InventoryMovement, UUID> {

	@EntityGraph(attributePaths = {"warehouse", "counterpartyWarehouse", "product", "performedBy"})
	List<InventoryMovement> findTop200ByWarehouseIdOrderByCreatedAtDescIdDesc(UUID warehouseId);

	@EntityGraph(attributePaths = {"warehouse", "counterpartyWarehouse", "product", "performedBy"})
	List<InventoryMovement> findTop200ByOrderByCreatedAtDescIdDesc();

	boolean existsByReceiptId(UUID receiptId);

	boolean existsByProductId(UUID productId);
}

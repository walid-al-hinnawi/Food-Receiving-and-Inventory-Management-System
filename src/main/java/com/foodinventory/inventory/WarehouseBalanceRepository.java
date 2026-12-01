package com.foodinventory.inventory;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface WarehouseBalanceRepository extends JpaRepository<WarehouseBalance, UUID> {

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("select b from WarehouseBalance b where b.warehouse.id = :warehouseId and b.product.id = :productId")
	Optional<WarehouseBalance> findForUpdate(
			@Param("warehouseId") UUID warehouseId, @Param("productId") UUID productId);

	@EntityGraph(attributePaths = {"warehouse", "product"})
	List<WarehouseBalance> findAllByWarehouseIdOrderByProductName(UUID warehouseId);

	@EntityGraph(attributePaths = {"warehouse", "product"})
	List<WarehouseBalance> findAllByOrderByWarehouseNameAscProductNameAsc();
}

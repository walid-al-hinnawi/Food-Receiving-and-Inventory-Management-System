package com.foodinventory.receiving;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.UUID;

public interface GoodsReceiptRepository extends JpaRepository<GoodsReceipt, UUID>, JpaSpecificationExecutor<GoodsReceipt> {

	boolean existsByReceiptReference(String receiptReference);

	boolean existsBySupplierId(UUID supplierId);

	boolean existsByReceivedById(UUID userId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("select receipt from GoodsReceipt receipt where receipt.id = :id")
	Optional<GoodsReceipt> findByIdForUpdate(@Param("id") UUID id);
}

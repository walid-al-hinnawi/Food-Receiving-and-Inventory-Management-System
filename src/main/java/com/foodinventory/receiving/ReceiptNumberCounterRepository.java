package com.foodinventory.receiving;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

public interface ReceiptNumberCounterRepository extends JpaRepository<ReceiptNumberCounter, Integer> {

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("select counter from ReceiptNumberCounter counter where counter.id = 1")
	ReceiptNumberCounter findCounterForUpdate();
}

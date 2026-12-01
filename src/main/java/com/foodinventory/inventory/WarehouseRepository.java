package com.foodinventory.inventory;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface WarehouseRepository extends JpaRepository<Warehouse, UUID> {

	List<Warehouse> findAllByOrderByNameAsc();

	Optional<Warehouse> findFirstByDefaultWarehouseTrue();

	boolean existsByNameIgnoreCase(String name);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("select w from Warehouse w where w.id = :id")
	Optional<Warehouse> findByIdForUpdate(@Param("id") UUID id);
}

package com.foodinventory.role;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface RoleRepository extends JpaRepository<Role, UUID> {

	Optional<Role> findByName(String name);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("select role from Role role where role.name = :name")
	Optional<Role> findByNameForUpdate(@Param("name") String name);

	List<Role> findAllByNameIn(Collection<String> names);
}

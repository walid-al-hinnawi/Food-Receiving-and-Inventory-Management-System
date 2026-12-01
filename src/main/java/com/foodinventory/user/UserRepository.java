package com.foodinventory.user;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {

	Optional<User> findByEmail(String email);

	@EntityGraph(attributePaths = {"roles", "roles.role"})
	@Query("select u from User u where u.email = :email")
	Optional<User> findWithRolesByEmail(@Param("email") String email);

	@EntityGraph(attributePaths = {"roles", "roles.role"})
	@Query("select distinct u from User u")
	List<User> findAllWithRoles();

	@EntityGraph(attributePaths = {"roles", "roles.role"})
	@Query("select u from User u where u.id = :id")
	Optional<User> findWithRolesById(@Param("id") UUID id);

	boolean existsByIdAndActiveTrue(UUID id);
}

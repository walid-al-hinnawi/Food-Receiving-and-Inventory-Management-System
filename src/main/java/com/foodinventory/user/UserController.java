package com.foodinventory.user;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PutMapping;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users")
@PreAuthorize("hasRole('ADMIN')")
public class UserController {

	private final UserManagementService userManagementService;

	public UserController(UserManagementService userManagementService) {
		this.userManagementService = userManagementService;
	}

	@GetMapping
	public List<UserResponse> listUsers() {
		return userManagementService.listUsers();
	}

	@GetMapping("/{id}")
	public UserResponse getUser(@PathVariable UUID id) {
		return userManagementService.getUser(id);
	}

	@PutMapping("/{id}")
	public UserResponse updateUser(
			@PathVariable UUID id,
			@Valid @RequestBody UpdateUserRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return userManagementService.updateUser(id, request, UUID.fromString(jwt.getSubject()));
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public UserResponse createUser(
			@Valid @RequestBody CreateUserRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return userManagementService.createUser(request, UUID.fromString(jwt.getSubject()));
	}

	@PatchMapping("/{id}/activation")
	public UserResponse setActive(
			@PathVariable UUID id,
			@Valid @RequestBody ActivationRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return userManagementService.setActive(id, request.active(), UUID.fromString(jwt.getSubject()));
	}
}

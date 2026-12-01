package com.foodinventory.user;

import org.springframework.stereotype.Component;

import java.util.stream.Collectors;

@Component
public class UserMapper {

	public UserResponse toResponse(User user) {
		return new UserResponse(
				user.getId(),
				user.getEmail(),
				user.getDisplayName(),
				user.isActive(),
				user.getRoles().stream()
						.map(userRole -> userRole.getRole().getName())
						.collect(Collectors.toUnmodifiableSet()));
	}
}

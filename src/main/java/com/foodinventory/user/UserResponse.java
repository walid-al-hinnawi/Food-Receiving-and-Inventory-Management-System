package com.foodinventory.user;

import java.util.Set;
import java.util.UUID;

public record UserResponse(
		UUID id,
		String username,
		String displayName,
		boolean active,
		Set<String> roles) {
}

package com.foodinventory.user;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;

import java.util.Set;

public record UpdateUserRequest(
		@NotBlank @Size(max = 160) String displayName,
		@NotEmpty Set<@NotBlank String> roles) {
}

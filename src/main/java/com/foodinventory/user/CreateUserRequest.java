package com.foodinventory.user;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;

import java.nio.charset.StandardCharsets;
import java.util.Set;

public record CreateUserRequest(
		@NotBlank @Email @Size(max = 320) String username,
		@NotBlank @Size(max = 160) String displayName,
		@NotBlank @Size(min = 12, max = 72) String password,
		@NotEmpty Set<@NotBlank String> roles) {

	@AssertTrue(message = "Password must not exceed 72 UTF-8 bytes")
	public boolean isBcryptCompatiblePasswordLength() {
		return password == null || password.getBytes(StandardCharsets.UTF_8).length <= 72;
	}
}

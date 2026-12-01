package com.foodinventory.auth;

import com.foodinventory.user.UserResponse;

public record TokenResponse(
		String tokenType,
		String accessToken,
		String refreshToken,
		long expiresIn,
		UserResponse user) {
}

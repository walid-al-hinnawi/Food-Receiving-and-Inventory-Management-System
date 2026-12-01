package com.foodinventory.auth;

import com.foodinventory.user.User;
import com.foodinventory.user.UserMapper;
import com.foodinventory.user.UserRepository;
import com.foodinventory.user.UserResponse;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

	private final AuthenticationManager authenticationManager;
	private final UserRepository userRepository;
	private final JwtTokenService tokenService;
	private final UserMapper userMapper;

	public AuthService(
			AuthenticationManager authenticationManager,
			UserRepository userRepository,
			JwtTokenService tokenService,
			UserMapper userMapper) {
		this.authenticationManager = authenticationManager;
		this.userRepository = userRepository;
		this.tokenService = tokenService;
		this.userMapper = userMapper;
	}

	@Transactional
	public TokenResponse login(LoginRequest request) {
		Authentication authentication;
		try {
			authentication = authenticationManager.authenticate(
					UsernamePasswordAuthenticationToken.unauthenticated(
							request.username().trim().toLowerCase(),
							request.password()));
		} catch (AuthenticationException exception) {
			throw new BadCredentialsException("Invalid username or password");
		}

		User user = userRepository.findWithRolesByEmail(authentication.getName())
				.orElseThrow(() -> new BadCredentialsException("Invalid username or password"));
		return tokenService.issueTokens(user);
	}

	public TokenResponse refresh(String refreshToken) {
		return tokenService.rotateRefreshToken(refreshToken);
	}

	public void logout(String refreshToken) {
		tokenService.revokeRefreshToken(refreshToken);
	}

	@Transactional(readOnly = true)
	public UserResponse currentUser(String subject) {
		User user;
		try {
			user = userRepository.findWithRolesById(java.util.UUID.fromString(subject))
					.orElseThrow(UserNotFoundException::new);
		} catch (IllegalArgumentException exception) {
			throw new UserNotFoundException();
		}
		return userMapper.toResponse(user);
	}
}

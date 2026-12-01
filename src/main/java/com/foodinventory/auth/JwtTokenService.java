package com.foodinventory.auth;

import com.foodinventory.user.RefreshToken;
import com.foodinventory.user.RefreshTokenRepository;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import com.foodinventory.user.UserMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;

@Service
public class JwtTokenService {

	private final JwtEncoder jwtEncoder;
	private final RefreshTokenRepository refreshTokenRepository;
	private final UserRepository userRepository;
	private final UserMapper userMapper;
	private final String issuer;
	private final long accessTokenTtlSeconds;
	private final long refreshTokenTtlSeconds;
	private final SecureRandom secureRandom = new SecureRandom();

	public JwtTokenService(
			JwtEncoder jwtEncoder,
			RefreshTokenRepository refreshTokenRepository,
			UserRepository userRepository,
			UserMapper userMapper,
			@Value("${app.security.jwt.issuer}") String issuer,
			@Value("${app.security.jwt.access-token-ttl-seconds}") long accessTokenTtlSeconds,
			@Value("${app.security.jwt.refresh-token-ttl-seconds}") long refreshTokenTtlSeconds) {
		this.jwtEncoder = jwtEncoder;
		this.refreshTokenRepository = refreshTokenRepository;
		this.userRepository = userRepository;
		this.userMapper = userMapper;
		this.issuer = issuer;
		if (accessTokenTtlSeconds <= 0 || refreshTokenTtlSeconds <= 0) {
			throw new IllegalArgumentException("JWT access and refresh token lifetimes must be positive");
		}
		this.accessTokenTtlSeconds = accessTokenTtlSeconds;
		this.refreshTokenTtlSeconds = refreshTokenTtlSeconds;
	}

	@Transactional
	public TokenResponse issueTokens(User user) {
		String accessToken = createAccessToken(user);
		String rawRefreshToken = createRefreshToken(user);
		return new TokenResponse("Bearer", accessToken, rawRefreshToken, accessTokenTtlSeconds, userMapper.toResponse(user));
	}

	@Transactional
	public TokenResponse rotateRefreshToken(String rawToken) {
		RefreshToken current = refreshTokenRepository.findByTokenHashAndRevokedAtIsNull(hash(rawToken))
				.filter(token -> token.getExpiresAt().isAfter(Instant.now()))
				.orElseThrow(InvalidRefreshTokenException::new);

		current.setRevokedAt(Instant.now());
		refreshTokenRepository.save(current);

		User user = userRepository.findWithRolesById(current.getUser().getId())
				.filter(User::isActive)
				.orElseThrow(InvalidRefreshTokenException::new);
		return issueTokens(user);
	}

	@Transactional
	public void revokeRefreshToken(String rawToken) {
		refreshTokenRepository.findByTokenHashAndRevokedAtIsNull(hash(rawToken))
				.ifPresent(token -> {
					token.setRevokedAt(Instant.now());
					refreshTokenRepository.save(token);
				});
	}

	private String createAccessToken(User user) {
		Instant issuedAt = Instant.now();
		List<String> roles = user.getRoles().stream()
				.map(userRole -> userRole.getRole().getName())
				.sorted()
				.toList();
		JwtClaimsSet claims = JwtClaimsSet.builder()
				.issuer(issuer)
				.issuedAt(issuedAt)
				.expiresAt(issuedAt.plusSeconds(accessTokenTtlSeconds))
				.subject(user.getId().toString())
				.claim("email", user.getEmail())
				.claim("roles", roles)
				.build();
		JwsHeader headers = JwsHeader.with(MacAlgorithm.HS256).build();
		return jwtEncoder.encode(JwtEncoderParameters.from(headers, claims)).getTokenValue();
	}

	private String createRefreshToken(User user) {
		byte[] tokenBytes = new byte[48];
		secureRandom.nextBytes(tokenBytes);
		String rawToken = Base64.getUrlEncoder().withoutPadding().encodeToString(tokenBytes);

		RefreshToken refreshToken = new RefreshToken();
		refreshToken.setUser(user);
		refreshToken.setTokenHash(hash(rawToken));
		refreshToken.setExpiresAt(Instant.now().plusSeconds(refreshTokenTtlSeconds));
		refreshTokenRepository.save(refreshToken);
		return rawToken;
	}

	private String hash(String rawToken) {
		try {
			byte[] digest = MessageDigest.getInstance("SHA-256")
					.digest(rawToken.getBytes(StandardCharsets.UTF_8));
			return HexFormat.of().formatHex(digest);
		} catch (NoSuchAlgorithmException exception) {
			throw new IllegalStateException("SHA-256 is not available", exception);
		}
	}
}

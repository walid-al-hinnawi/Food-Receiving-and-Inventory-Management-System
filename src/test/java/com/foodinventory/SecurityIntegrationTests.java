package com.foodinventory;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.foodinventory.role.Role;
import com.foodinventory.role.RoleRepository;
import com.foodinventory.config.InitialAdminBootstrapService;
import com.foodinventory.user.RefreshTokenRepository;
import com.foodinventory.user.RefreshToken;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import com.foodinventory.user.UserRole;
import com.foodinventory.user.UserRoleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class SecurityIntegrationTests {

	private static final String PASSWORD = "correct-horse-battery";

	@Autowired
	private MockMvc mockMvc;

	@Autowired
	private ObjectMapper objectMapper;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private UserRoleRepository userRoleRepository;

	@Autowired
	private RoleRepository roleRepository;

	@Autowired
	private RefreshTokenRepository refreshTokenRepository;

	@Autowired
	private PasswordEncoder passwordEncoder;

	@Autowired
	private InitialAdminBootstrapService initialAdminBootstrapService;

	@Autowired
	private JwtEncoder jwtEncoder;

	@Autowired
	private JdbcTemplate jdbcTemplate;

	@BeforeEach
	void cleanUsersAndRefreshTokens() {
		jdbcTemplate.update("DELETE FROM attachments");
		jdbcTemplate.update("DELETE FROM attachment_storage_operations");
		jdbcTemplate.update("DELETE FROM quality_inspections");
		jdbcTemplate.update("DELETE FROM goods_receipt_items");
		jdbcTemplate.update("DELETE FROM goods_receipts");
		jdbcTemplate.update("DELETE FROM audit_logs");
		jdbcTemplate.update("DELETE FROM products");
		jdbcTemplate.update("DELETE FROM suppliers");
		refreshTokenRepository.deleteAll();
		userRoleRepository.deleteAll();
		userRepository.deleteAll();
	}

	@Test
	void successfulLoginReturnsJwtAndBcryptHashedPassword() throws Exception {
		User user = createUser("receiver@example.com", true, "RECEIVER");

		JsonNode response = login(user.getEmail(), PASSWORD, 200);

		assertThat(response.path("accessToken").asText()).isNotBlank();
		assertThat(response.path("refreshToken").asText()).isNotBlank();
		assertThat(response.path("user").path("roles").get(0).asText()).isEqualTo("RECEIVER");
		assertThat(userRepository.findById(user.getId()).orElseThrow().getPasswordHash())
				.startsWith("$2");
		assertThat(passwordEncoder.matches(PASSWORD,
				userRepository.findById(user.getId()).orElseThrow().getPasswordHash())).isTrue();
		assertThat(jdbcTemplate.queryForObject("SELECT token_hash FROM refresh_tokens", String.class))
				.isNotEqualTo(response.path("refreshToken").asText());
		mockMvc.perform(get("/api/v1/auth/me")
						.header("Authorization", "Bearer " + response.path("accessToken").asText()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.username").value(user.getEmail()));
	}

	@Test
	void localPasswordResetChangesOnlyExistingAdminPassword() throws Exception {
		User admin = createUser("admin@example.com", true, "ADMIN");
		String newPassword = "new-secure-password-2026";

		initialAdminBootstrapService.resetExistingAdminPassword(admin.getEmail(), newPassword);

		login(admin.getEmail(), PASSWORD, 401);
		assertThat(login(admin.getEmail(), newPassword, 200).path("accessToken").asText()).isNotBlank();
		assertThat(userRepository.findWithRolesById(admin.getId()).orElseThrow().getRoles())
				.anyMatch(userRole -> "ADMIN".equals(userRole.getRole().getName()));
		assertThat(jdbcTemplate.queryForObject(
				"SELECT COUNT(*) FROM audit_logs WHERE action = 'USER_PASSWORD_RESET'", Integer.class))
				.isEqualTo(1);
	}

	@Test
	void localPasswordResetCannotTargetNonAdminAccount() {
		User viewer = createUser("viewer@example.com", true, "VIEWER");

		org.assertj.core.api.Assertions.assertThatThrownBy(() ->
						initialAdminBootstrapService.resetExistingAdminPassword(
								viewer.getEmail(), "new-secure-password-2026"))
				.isInstanceOf(IllegalStateException.class)
				.hasMessageContaining("existing account with the ADMIN role");
	}

	@Test
	void invalidCredentialsAndDisabledAccountsAreUnauthorized() throws Exception {
		createUser("enabled@example.com", true, "VIEWER");
		createUser("disabled@example.com", false, "VIEWER");

		login("enabled@example.com", "wrong-password", 401);
		login("disabled@example.com", PASSWORD, 401);
	}

	@Test
	void corsAllowsFlutterWebDevelopmentPortPreflight() throws Exception {
		mockMvc.perform(options("/api/v1/auth/login")
						.header("Origin", "http://localhost:58389")
						.header("Access-Control-Request-Method", "POST")
						.header("Access-Control-Request-Headers", "content-type"))
				.andExpect(status().isOk())
				.andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
						.string("Access-Control-Allow-Origin", "http://localhost:58389"))
				.andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
						.string("Access-Control-Allow-Methods", org.hamcrest.Matchers.containsString("POST")));
	}

	@Test
	void missingAndExpiredAccessTokensAreUnauthorized() throws Exception {
		mockMvc.perform(get("/api/v1/auth/me"))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.error").value("unauthorized"));

		User user = createUser("viewer@example.com", true, "VIEWER");
		Instant now = Instant.now();
		String expiredToken = jwtEncoder.encode(JwtEncoderParameters.from(
				JwsHeader.with(MacAlgorithm.HS256).build(), JwtClaimsSet.builder()
				.issuer("food-inventory-test")
				.subject(user.getId().toString())
				.issuedAt(now.minusSeconds(120))
				.expiresAt(now.minusSeconds(60))
				.claim("roles", List.of("VIEWER"))
				.build())).getTokenValue();

		mockMvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + expiredToken))
				.andExpect(status().isUnauthorized());
	}

	@Test
	void rolesProtectUserAdministrationAndAdminCanAccessIt() throws Exception {
		User receiver = createUser("receiver@example.com", true, "RECEIVER");
		User admin = createUser("admin@example.com", true, "ADMIN");
		User viewer = createUser("viewer@example.com", true, "VIEWER");
		String receiverToken = login(receiver.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String adminToken = login(admin.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String viewerToken = login(viewer.getEmail(), PASSWORD, 200).path("accessToken").asText();

		mockMvc.perform(get("/api/v1/users").header("Authorization", "Bearer " + receiverToken))
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.error").value("forbidden"));

		mockMvc.perform(get("/api/v1/users").header("Authorization", "Bearer " + adminToken))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$[?(@.username == 'admin@example.com')]").exists());
		mockMvc.perform(post("/api/v1/receipts").header("Authorization", "Bearer " + receiverToken))
				.andExpect(status().isBadRequest());
		mockMvc.perform(post("/api/v1/receipts").header("Authorization", "Bearer " + adminToken))
				.andExpect(status().isBadRequest());
		mockMvc.perform(post("/api/v1/receipts").header("Authorization", "Bearer " + viewerToken))
				.andExpect(status().isForbidden());

		mockMvc.perform(post("/api/v1/users")
						.header("Authorization", "Bearer " + adminToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content("""
								{"username":"new-user@example.com","displayName":"New User","password":"long-enough-password","roles":["RECEIVER","VIEWER"]}
								"""))
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.roles.length()").value(2));
		assertThat(passwordEncoder.matches("long-enough-password",
				userRepository.findByEmail("new-user@example.com").orElseThrow().getPasswordHash())).isTrue();
	}

	@Test
	void userAndRoleChangesAreAuditedWithoutPersistingPasswords() throws Exception {
		User admin = createUser("admin-audit@example.com", true, "ADMIN");
		String adminToken = login(admin.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String correlationId = "user-audit-correlation-01";

		String created = mockMvc.perform(post("/api/v1/users")
						.header("Authorization", "Bearer " + adminToken)
						.header("X-Correlation-ID", correlationId)
						.contentType(MediaType.APPLICATION_JSON)
						.content("""
								{"username":"audited-user@example.com","displayName":"Audited User","password":"sensitive-password-value","roles":["RECEIVER","VIEWER"]}
								"""))
				.andExpect(status().isCreated())
				.andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
						.string("X-Correlation-ID", correlationId))
				.andReturn().getResponse().getContentAsString();
		String userId = objectMapper.readTree(created).path("id").asText();

		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", "Bearer " + adminToken)
						.param("userId", admin.getId().toString())
						.param("entityId", userId)
						.param("action", "USER_CREATED"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].newValue.username").value("audited-user@example.com"))
				.andExpect(jsonPath("$.content[0].newValue.password").doesNotExist())
				.andExpect(jsonPath("$.content[0].correlationId").value(correlationId));

		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", "Bearer " + adminToken)
						.param("entityType", "UserRole")
						.param("entityId", userId)
						.param("action", "USER_ROLES_ASSIGNED"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.content[0].newValue").isArray())
				.andExpect(jsonPath("$.content[0].newValue[0]").value("RECEIVER"));

		mockMvc.perform(patch("/api/v1/users/{id}/activation", userId)
						.header("Authorization", "Bearer " + adminToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"active\":false}"))
				.andExpect(status().isOk());
		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", "Bearer " + adminToken)
						.param("action", "USER_DEACTIVATED")
						.param("entityId", userId))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].newValue.active").value(false));

		mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
						.delete("/api/v1/audit-logs/{id}", UUID.randomUUID())
						.header("Authorization", "Bearer " + adminToken))
				.andExpect(status().isMethodNotAllowed());
	}

	@Test
	void adminCanEditUserDisplayNameAndRolesButOtherRolesCannot() throws Exception {
		User admin = createUser("admin-edit@example.com", true, "ADMIN");
		User target = createUser("target-edit@example.com", true, "VIEWER");
		User receiver = createUser("receiver-edit@example.com", true, "RECEIVER");
		String adminToken = login(admin.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String receiverToken = login(receiver.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String update = """
				{"displayName":"Updated Display","roles":["RECEIVER","QUALITY_INSPECTOR"]}
				""";

		mockMvc.perform(put("/api/v1/users/{id}", target.getId())
						.header("Authorization", "Bearer " + receiverToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content(update))
				.andExpect(status().isForbidden());

		mockMvc.perform(put("/api/v1/users/{id}", target.getId())
						.header("Authorization", "Bearer " + adminToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content(update))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.username").value("target-edit@example.com"))
				.andExpect(jsonPath("$.displayName").value("Updated Display"))
				.andExpect(jsonPath("$.roles.length()").value(2))
				.andExpect(jsonPath("$.roles").value(org.hamcrest.Matchers.containsInAnyOrder(
						"RECEIVER", "QUALITY_INSPECTOR")));
	}

	@Test
	void refreshRotatesTokenAndLogoutInvalidatesIt() throws Exception {
		User user = createUser("viewer@example.com", true, "VIEWER");
		String firstRefreshToken = login(user.getEmail(), PASSWORD, 200).path("refreshToken").asText();

		JsonNode rotated = objectMapper.readTree(mockMvc.perform(post("/api/v1/auth/refresh")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", firstRefreshToken))))
				.andExpect(status().isOk())
				.andReturn()
				.getResponse()
				.getContentAsString());
		String rotatedRefreshToken = rotated.path("refreshToken").asText();
		assertThat(rotatedRefreshToken).isNotBlank().isNotEqualTo(firstRefreshToken);

		mockMvc.perform(post("/api/v1/auth/refresh")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", firstRefreshToken))))
				.andExpect(status().isUnauthorized());

		mockMvc.perform(post("/api/v1/auth/logout")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", rotatedRefreshToken))))
				.andExpect(status().isNoContent());

		mockMvc.perform(post("/api/v1/auth/refresh")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", rotatedRefreshToken))))
				.andExpect(status().isUnauthorized());
	}

	@Test
	void expiredRefreshTokenCannotBeUsed() throws Exception {
		User user = createUser("viewer@example.com", true, "VIEWER");
		String refreshToken = login(user.getEmail(), PASSWORD, 200).path("refreshToken").asText();
		RefreshToken storedToken = refreshTokenRepository.findAll().get(0);
		storedToken.setExpiresAt(Instant.now().minusSeconds(1));
		refreshTokenRepository.save(storedToken);

		mockMvc.perform(post("/api/v1/auth/refresh")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", refreshToken))))
				.andExpect(status().isUnauthorized());
	}

	@Test
	void deactivatingUserImmediatelyBlocksAccessAndRevokesRefreshTokens() throws Exception {
		User admin = createUser("admin@example.com", true, "ADMIN");
		User target = createUser("target@example.com", true, "VIEWER");
		String adminToken = login(admin.getEmail(), PASSWORD, 200).path("accessToken").asText();
		String targetRefresh = login(target.getEmail(), PASSWORD, 200).path("refreshToken").asText();
		String targetAccess = login(target.getEmail(), PASSWORD, 200).path("accessToken").asText();

		mockMvc.perform(patch("/api/v1/users/{id}/activation", target.getId())
						.header("Authorization", "Bearer " + adminToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"active\":false}"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.active").value(false));

		mockMvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + targetAccess))
				.andExpect(status().isUnauthorized());
		mockMvc.perform(post("/api/v1/auth/refresh")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(java.util.Map.of("refreshToken", targetRefresh))))
				.andExpect(status().isUnauthorized());

		mockMvc.perform(patch("/api/v1/users/{id}/activation", target.getId())
						.header("Authorization", "Bearer " + adminToken)
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"active\":true}"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.active").value(true));
		login(target.getEmail(), PASSWORD, 200);
	}

	private JsonNode login(String username, String password, int expectedStatus) throws Exception {
		String response = mockMvc.perform(post("/api/v1/auth/login")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(
								java.util.Map.of("username", username, "password", password))))
				.andExpect(status().is(expectedStatus))
				.andReturn()
				.getResponse()
				.getContentAsString();
		return response.isEmpty() ? objectMapper.createObjectNode() : objectMapper.readTree(response);
	}

	private User createUser(String email, boolean active, String... roleNames) {
		User user = new User();
		user.setEmail(email);
		user.setDisplayName(email);
		user.setPasswordHash(passwordEncoder.encode(PASSWORD));
		user.setActive(active);
		user = userRepository.save(user);

		for (String roleName : roleNames) {
			Role role = roleRepository.findByName(roleName).orElseThrow();
			UserRole userRole = new UserRole();
			userRole.setUser(user);
			userRole.setRole(role);
			userRoleRepository.save(userRole);
		}
		return user;
	}
}

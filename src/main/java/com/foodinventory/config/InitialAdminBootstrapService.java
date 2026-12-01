package com.foodinventory.config;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.role.Role;
import com.foodinventory.role.RoleRepository;
import com.foodinventory.user.CreateUserRequest;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import com.foodinventory.user.UserRole;
import com.foodinventory.user.UserRoleRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import jakarta.validation.Validator;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Set;

@Service
public class InitialAdminBootstrapService {

	private final UserRepository userRepository;
	private final UserRoleRepository userRoleRepository;
	private final RoleRepository roleRepository;
	private final PasswordEncoder passwordEncoder;
	private final Validator validator;
	private final AuditLogService auditLogService;

	public InitialAdminBootstrapService(
			UserRepository userRepository,
			UserRoleRepository userRoleRepository,
			RoleRepository roleRepository,
			PasswordEncoder passwordEncoder,
			Validator validator,
			AuditLogService auditLogService) {
		this.userRepository = userRepository;
		this.userRoleRepository = userRoleRepository;
		this.roleRepository = roleRepository;
		this.passwordEncoder = passwordEncoder;
		this.validator = validator;
		this.auditLogService = auditLogService;
	}

	@Transactional
	public boolean createInitialAdmin(String username, String password) {
		if (userRepository.count() != 0) {
			return false;
		}
		validateCredentials(username, password, "Initial admin");

		Role adminRole = roleRepository.findByNameForUpdate("ADMIN")
				.orElseThrow(() -> new IllegalStateException("ADMIN role was not seeded by the database migration"));
		User admin = new User();
		admin.setEmail(username.trim().toLowerCase(Locale.ROOT));
		admin.setDisplayName("System Administrator");
		admin.setPasswordHash(passwordEncoder.encode(password));
		admin.setActive(true);
		admin = userRepository.save(admin);

		UserRole userRole = new UserRole();
		userRole.setUser(admin);
		userRole.setRole(adminRole);
		userRoleRepository.save(userRole);
		admin.getRoles().add(userRole);
		auditLogService.record(null, "USER_CREATED", "User", admin.getId(), null,
				new BootstrapUserAuditValue(admin.getEmail(), admin.getDisplayName(), true), null);
		auditLogService.record(null, "USER_ROLES_ASSIGNED", "UserRole", admin.getId(), null,
				Set.of("ADMIN"), null);
		return true;
	}

	@Transactional
	public void resetExistingAdminPassword(String username, String password) {
		validateCredentials(username, password, "Admin password reset");
		String normalizedUsername = username.trim().toLowerCase(Locale.ROOT);
		User admin = userRepository.findWithRolesByEmail(normalizedUsername)
				.filter(user -> user.getRoles().stream()
						.anyMatch(userRole -> "ADMIN".equals(userRole.getRole().getName())))
				.orElseThrow(() -> new IllegalStateException(
						"Admin password reset requires an existing account with the ADMIN role"));

		admin.setPasswordHash(passwordEncoder.encode(password));
		userRepository.save(admin);
		auditLogService.record(null, "USER_PASSWORD_RESET", "User", admin.getId(), null,
				new BootstrapUserAuditValue(admin.getEmail(), admin.getDisplayName(), admin.isActive()), null);
	}

	private void validateCredentials(String username, String password, String operation) {
		if (username.isBlank() || password.length() < 12
				|| password.getBytes(StandardCharsets.UTF_8).length > 72) {
			throw new IllegalStateException(operation
					+ " requires a username and a password of at least 12 characters and no more than 72 UTF-8 bytes");
		}
		if (!validator.validate(new CreateUserRequest(
				username,
				"System Administrator",
				password,
				Set.of("ADMIN"))).isEmpty()) {
			throw new IllegalStateException(operation + " username must be a valid email address");
		}
	}

	private record BootstrapUserAuditValue(String username, String displayName, boolean active) {
	}
}

package com.foodinventory.user;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.auth.EmailAlreadyInUseException;
import com.foodinventory.auth.InvalidRoleException;
import com.foodinventory.auth.SystemRole;
import com.foodinventory.auth.UserNotFoundException;
import com.foodinventory.role.Role;
import com.foodinventory.role.RoleRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class UserManagementService {

	private final UserRepository userRepository;
	private final UserRoleRepository userRoleRepository;
	private final RoleRepository roleRepository;
	private final RefreshTokenRepository refreshTokenRepository;
	private final PasswordEncoder passwordEncoder;
	private final UserMapper userMapper;
	private final AuditLogService auditLogService;

	public UserManagementService(
			UserRepository userRepository,
			UserRoleRepository userRoleRepository,
			RoleRepository roleRepository,
			RefreshTokenRepository refreshTokenRepository,
			PasswordEncoder passwordEncoder,
			UserMapper userMapper,
			AuditLogService auditLogService) {
		this.userRepository = userRepository;
		this.userRoleRepository = userRoleRepository;
		this.roleRepository = roleRepository;
		this.refreshTokenRepository = refreshTokenRepository;
		this.passwordEncoder = passwordEncoder;
		this.userMapper = userMapper;
		this.auditLogService = auditLogService;
	}

	@Transactional(readOnly = true)
	public List<UserResponse> listUsers() {
		return userRepository.findAllWithRoles().stream().map(userMapper::toResponse).toList();
	}

	@Transactional(readOnly = true)
	public UserResponse getUser(UUID id) {
		return userRepository.findWithRolesById(id)
				.map(userMapper::toResponse)
				.orElseThrow(UserNotFoundException::new);
	}

	@Transactional
	public UserResponse createUser(CreateUserRequest request, UUID actorId) {
		String username = request.username().trim().toLowerCase(Locale.ROOT);
		if (userRepository.findByEmail(username).isPresent()) {
			throw new EmailAlreadyInUseException();
		}

		Set<String> requestedRoleNames = request.roles().stream()
				.map(role -> role.trim().toUpperCase(Locale.ROOT))
				.collect(Collectors.toUnmodifiableSet());
		if (requestedRoleNames.stream().anyMatch(role -> {
			try {
				SystemRole.valueOf(role);
				return false;
			} catch (IllegalArgumentException exception) {
				return true;
			}
		})) {
			throw new InvalidRoleException();
		}

		List<Role> roles = roleRepository.findAllByNameIn(requestedRoleNames);
		if (roles.size() != requestedRoleNames.size()) {
			throw new InvalidRoleException();
		}

		User user = new User();
		user.setEmail(username);
		user.setDisplayName(request.displayName().trim());
		user.setPasswordHash(passwordEncoder.encode(request.password()));
		user.setActive(true);
		user = userRepository.save(user);

		for (Role role : roles) {
			UserRole userRole = new UserRole();
			userRole.setUser(user);
			userRole.setRole(role);
			userRoleRepository.save(userRole);
			user.getRoles().add(userRole);
		}
		auditLogService.record(actorId, "USER_CREATED", "User", user.getId(), null,
				new UserAuditValue(user.getEmail(), user.getDisplayName(), true), null);
		auditLogService.record(actorId, "USER_ROLES_ASSIGNED", "UserRole", user.getId(), null,
				requestedRoleNames.stream().sorted().toList(), null);
		return userMapper.toResponse(user);
	}

	@Transactional
	public UserResponse setActive(UUID id, boolean active, UUID actorId) {
		User user = userRepository.findWithRolesById(id).orElseThrow(UserNotFoundException::new);
		boolean previous = user.isActive();
		user.setActive(active);
		userRepository.save(user);
		if (previous != active) {
			auditLogService.record(actorId, active ? "USER_ACTIVATED" : "USER_DEACTIVATED",
					"User", user.getId(),
					new UserAuditValue(user.getEmail(), user.getDisplayName(), previous),
					new UserAuditValue(user.getEmail(), user.getDisplayName(), active),
					null);
		}
		if (!active) {
			Instant revokedAt = Instant.now();
			List<RefreshToken> activeTokens = refreshTokenRepository.findAllByUserIdAndRevokedAtIsNull(id);
			activeTokens.forEach(token -> token.setRevokedAt(revokedAt));
			refreshTokenRepository.saveAll(activeTokens);
		}
		return userMapper.toResponse(user);
	}

	@Transactional
	public UserResponse updateUser(UUID id, UpdateUserRequest request, UUID actorId) {
		User user = userRepository.findWithRolesById(id).orElseThrow(UserNotFoundException::new);
		String displayName = request.displayName().trim();
		Set<String> requestedRoleNames = request.roles().stream()
				.map(role -> role.trim().toUpperCase(Locale.ROOT))
				.collect(Collectors.toUnmodifiableSet());
		if (requestedRoleNames.stream().anyMatch(role -> {
			try {
				SystemRole.valueOf(role);
				return false;
			} catch (IllegalArgumentException exception) {
				return true;
			}
		})) {
			throw new InvalidRoleException();
		}

		List<Role> roles = roleRepository.findAllByNameIn(requestedRoleNames);
		if (roles.size() != requestedRoleNames.size()) {
			throw new InvalidRoleException();
		}

		String previousDisplayName = user.getDisplayName();
		Set<String> previousRoleNames = user.getRoles().stream()
				.map(userRole -> userRole.getRole().getName())
				.collect(Collectors.toUnmodifiableSet());
		user.setDisplayName(displayName);
		if (!previousRoleNames.equals(requestedRoleNames)) {
			List<UserRole> currentRoles = userRoleRepository.findAllByUserId(id);
			userRoleRepository.deleteAll(currentRoles);
			userRoleRepository.flush();
			user.getRoles().clear();
			for (Role role : roles) {
				UserRole userRole = new UserRole();
				userRole.setUser(user);
				userRole.setRole(role);
				userRoleRepository.save(userRole);
				user.getRoles().add(userRole);
			}
		}

		user = userRepository.save(user);
		if (!previousDisplayName.equals(displayName)) {
			auditLogService.record(actorId, "USER_UPDATED", "User", id,
					new UserAuditValue(user.getEmail(), previousDisplayName, user.isActive()),
					new UserAuditValue(user.getEmail(), displayName, user.isActive()), null);
		}
		if (!previousRoleNames.equals(requestedRoleNames)) {
			auditLogService.record(actorId, "USER_ROLES_ASSIGNED", "UserRole", id,
					previousRoleNames.stream().sorted().toList(),
					requestedRoleNames.stream().sorted().toList(), null);
		}
		return userMapper.toResponse(user);
	}

	private record UserAuditValue(String username, String displayName, boolean active) {
	}
}

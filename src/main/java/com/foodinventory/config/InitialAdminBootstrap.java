package com.foodinventory.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
public class InitialAdminBootstrap implements ApplicationRunner {

	private static final Logger logger = LoggerFactory.getLogger(InitialAdminBootstrap.class);

	private final InitialAdminBootstrapService bootstrapService;
	private final String username;
	private final String password;
	private final boolean passwordResetEnabled;
	private final String passwordResetUsername;
	private final String passwordResetPassword;

	public InitialAdminBootstrap(
			InitialAdminBootstrapService bootstrapService,
			@Value("${INITIAL_ADMIN_USERNAME:}") String username,
			@Value("${INITIAL_ADMIN_PASSWORD:}") String password,
			@Value("${LOCAL_ADMIN_PASSWORD_RESET_ENABLED:false}") boolean passwordResetEnabled,
			@Value("${LOCAL_ADMIN_PASSWORD_RESET_USERNAME:}") String passwordResetUsername,
			@Value("${LOCAL_ADMIN_PASSWORD_RESET_PASSWORD:}") String passwordResetPassword) {
		this.bootstrapService = bootstrapService;
		this.username = username;
		this.password = password;
		this.passwordResetEnabled = passwordResetEnabled;
		this.passwordResetUsername = passwordResetUsername;
		this.passwordResetPassword = passwordResetPassword;
	}

	@Override
	public void run(ApplicationArguments args) {
		if (passwordResetEnabled) {
			bootstrapService.resetExistingAdminPassword(passwordResetUsername, passwordResetPassword);
			logger.warn("Reset password for the configured existing administrator; disable LOCAL_ADMIN_PASSWORD_RESET_ENABLED and remove its credentials now");
			return;
		}
		if (!passwordResetUsername.isBlank() || !passwordResetPassword.isBlank()) {
			throw new IllegalStateException(
					"Set LOCAL_ADMIN_PASSWORD_RESET_ENABLED=true to use local admin password reset credentials");
		}
		if (username.isBlank() && password.isBlank()) {
			return;
		}
		if (username.isBlank() || password.isBlank()) {
			throw new IllegalStateException("Set both INITIAL_ADMIN_USERNAME and INITIAL_ADMIN_PASSWORD to bootstrap the first admin");
		}
		if (bootstrapService.createInitialAdmin(username, password)) {
			logger.info("Created initial administrator account from bootstrap environment configuration");
		} else {
			logger.warn("Initial administrator bootstrap skipped because users already exist");
		}
	}
}

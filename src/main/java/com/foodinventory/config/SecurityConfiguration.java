package com.foodinventory.config;

import com.foodinventory.audit.CorrelationIdFilter;
import com.foodinventory.user.UserRepository;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.oauth2.server.resource.web.authentication.BearerTokenAuthenticationFilter;
import org.springframework.http.HttpMethod;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.Base64;
import java.util.List;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfiguration {

	@Bean
	UserStatusFilter userStatusFilter(UserRepository userRepository) {
		return new UserStatusFilter(userRepository);
	}

	@Bean
	CorrelationIdFilter correlationIdFilter() {
		return new CorrelationIdFilter();
	}

	@Bean
	FilterRegistrationBean<CorrelationIdFilter> correlationIdFilterRegistration(CorrelationIdFilter filter) {
		FilterRegistrationBean<CorrelationIdFilter> registration = new FilterRegistrationBean<>(filter);
		registration.setEnabled(false);
		return registration;
	}

	@Bean
	FilterRegistrationBean<UserStatusFilter> userStatusFilterRegistration(UserStatusFilter filter) {
		FilterRegistrationBean<UserStatusFilter> registration = new FilterRegistrationBean<>(filter);
		registration.setEnabled(false);
		return registration;
	}

	@Bean
	PasswordEncoder passwordEncoder() {
		return new BCryptPasswordEncoder();
	}

	@Bean
	AuthenticationManager authenticationManager(
			UserDetailsService userDetailsService,
			PasswordEncoder passwordEncoder) {
		DaoAuthenticationProvider provider = new DaoAuthenticationProvider(userDetailsService);
		provider.setPasswordEncoder(passwordEncoder);
		return new ProviderManager(provider);
	}

	@Bean
	JwtEncoder jwtEncoder(@Value("${app.security.jwt.secret}") String encodedSecret) {
		return new NimbusJwtEncoder(new ImmutableSecret<>(jwtKey(encodedSecret)));
	}

	@Bean
	JwtDecoder jwtDecoder(
			@Value("${app.security.jwt.secret}") String encodedSecret,
			@Value("${app.security.jwt.issuer}") String issuer) {
		NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(jwtKey(encodedSecret))
				.macAlgorithm(MacAlgorithm.HS256)
				.build();
		decoder.setJwtValidator(JwtValidators.createDefaultWithIssuer(issuer));
		return decoder;
	}

	@Bean
	JwtAuthenticationConverter jwtAuthenticationConverter() {
		JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
		converter.setJwtGrantedAuthoritiesConverter(jwt -> {
			List<String> roles = jwt.getClaimAsStringList("roles");
			return roles == null ? List.of() : roles.stream()
					.<GrantedAuthority>map(role -> new SimpleGrantedAuthority("ROLE_" + role))
					.toList();
		});
		return converter;
	}

	@Bean
	SecurityFilterChain securityFilterChain(
			HttpSecurity http,
			JwtAuthenticationConverter jwtAuthenticationConverter,
			UserStatusFilter userStatusFilter,
			CorrelationIdFilter correlationIdFilter,
			AuthenticationEntryPoint authenticationEntryPoint,
			AccessDeniedHandler accessDeniedHandler) throws Exception {
		http
				.csrf(csrf -> csrf.disable())
				.cors(Customizer.withDefaults())
				.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
				.exceptionHandling(exceptions -> exceptions
						.authenticationEntryPoint(authenticationEntryPoint)
						.accessDeniedHandler(accessDeniedHandler))
				.authorizeHttpRequests(authorize -> authorize
						.requestMatchers("/api/v1/auth/login", "/api/v1/auth/refresh", "/api/v1/auth/logout").permitAll()
						.requestMatchers("/api/v1/auth/me").authenticated()
						.requestMatchers("/api/v1/users/**").hasRole("ADMIN")
						.requestMatchers("/api/v1/audit-logs/**").hasRole("ADMIN")
						.requestMatchers(HttpMethod.GET, "/api/v1/warehouses/**", "/api/v1/inventory/**")
						.hasAnyRole("ADMIN", "RECEIVER", "QUALITY_INSPECTOR", "VIEWER")
						.requestMatchers(HttpMethod.POST, "/api/v1/warehouses/**").hasRole("ADMIN")
						.requestMatchers(HttpMethod.POST, "/api/v1/inventory/**").hasAnyRole("ADMIN", "RECEIVER")
						.requestMatchers(HttpMethod.POST, "/api/v1/receipts/*/approve")
						.hasAnyRole("ADMIN", "QUALITY_INSPECTOR")
						.requestMatchers(HttpMethod.POST, "/api/v1/receipts/*/reject")
						.hasAnyRole("ADMIN", "QUALITY_INSPECTOR")
						.requestMatchers(HttpMethod.GET, "/api/v1/inspections/**",
								"/api/v1/receipt-items/*/inspections")
						.hasAnyRole("ADMIN", "QUALITY_INSPECTOR")
						.requestMatchers(HttpMethod.POST, "/api/v1/receipt-items/*/inspections")
						.hasAnyRole("ADMIN", "QUALITY_INSPECTOR")
						.requestMatchers(HttpMethod.GET, "/api/v1/receipt-items/*/attachments",
								"/api/v1/attachments/*")
						.hasAnyRole("ADMIN", "RECEIVER", "QUALITY_INSPECTOR", "VIEWER")
						.requestMatchers(HttpMethod.POST, "/api/v1/receipt-items/*/attachments")
						.hasAnyRole("ADMIN", "RECEIVER", "QUALITY_INSPECTOR")
						.requestMatchers(HttpMethod.DELETE, "/api/v1/attachments/*")
						.hasAnyRole("ADMIN", "RECEIVER")
						.requestMatchers(HttpMethod.GET, "/api/v1/receipts/**")
						.hasAnyRole("ADMIN", "RECEIVER", "QUALITY_INSPECTOR", "VIEWER")
						.requestMatchers(HttpMethod.POST, "/api/v1/receipts/**")
						.hasAnyRole("ADMIN", "RECEIVER")
						.requestMatchers(HttpMethod.PUT, "/api/v1/receipts/**")
						.hasAnyRole("ADMIN", "RECEIVER")
						.requestMatchers(HttpMethod.PATCH, "/api/v1/receipts/**")
						.hasAnyRole("ADMIN", "RECEIVER")
						.requestMatchers(HttpMethod.DELETE, "/api/v1/receipts/**")
						.hasRole("ADMIN")
						.requestMatchers(HttpMethod.GET, "/api/v1/products/**", "/api/v1/suppliers/**")
						.hasAnyRole("ADMIN", "RECEIVER", "QUALITY_INSPECTOR", "VIEWER")
						.requestMatchers("/api/v1/products/**", "/api/v1/suppliers/**")
						.hasRole("ADMIN")
						.requestMatchers(HttpMethod.GET, "/api/v1/reports/**")
						.hasAnyRole("ADMIN", "VIEWER")
						.requestMatchers("/api/v1/reports/**", "/api/v1/settings/**")
						.hasRole("ADMIN")
						.requestMatchers("/actuator/health", "/actuator/health/**", "/actuator/info").permitAll()
						.requestMatchers("/api/v1/**").denyAll()
						.anyRequest().denyAll())
				.oauth2ResourceServer(resourceServer -> resourceServer
						.authenticationEntryPoint(authenticationEntryPoint)
						.accessDeniedHandler(accessDeniedHandler)
						.jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter)));
		http.addFilterBefore(correlationIdFilter, BearerTokenAuthenticationFilter.class);
		http.addFilterAfter(userStatusFilter, BearerTokenAuthenticationFilter.class);
		return http.build();
	}

	@Bean
	CorsConfigurationSource corsConfigurationSource(
			@Value("${app.cors.allowed-origins}") String allowedOrigins) {
		CorsConfiguration configuration = new CorsConfiguration();
		configuration.setAllowedOriginPatterns(List.of(allowedOrigins.split("\\s*,\\s*")));
		configuration.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
		configuration.setAllowedHeaders(List.of("Authorization", "Content-Type", "Accept"));
		configuration.setExposedHeaders(List.of("WWW-Authenticate"));
		configuration.setAllowCredentials(false);
		UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
		source.registerCorsConfiguration("/**", configuration);
		return source;
	}

	private SecretKey jwtKey(String encodedSecret) {
		byte[] keyBytes;
		try {
			keyBytes = Base64.getDecoder().decode(encodedSecret);
		} catch (IllegalArgumentException exception) {
			throw new IllegalStateException("JWT_SECRET must be a Base64-encoded key", exception);
		}
		if (keyBytes.length < 32) {
			throw new IllegalStateException("JWT_SECRET must decode to at least 32 bytes");
		}
		return new SecretKeySpec(keyBytes, "HmacSHA256");
	}

}

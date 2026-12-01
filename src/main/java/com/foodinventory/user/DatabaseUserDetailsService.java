package com.foodinventory.user;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class DatabaseUserDetailsService implements UserDetailsService {

	private final UserRepository userRepository;

	public DatabaseUserDetailsService(UserRepository userRepository) {
		this.userRepository = userRepository;
	}

	@Override
	public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
		User user = userRepository.findWithRolesByEmail(username.trim().toLowerCase())
				.orElseThrow(() -> new UsernameNotFoundException("Invalid username or password"));

		var authorities = user.getRoles().stream()
				.map(userRole -> new SimpleGrantedAuthority("ROLE_" + userRole.getRole().getName()))
				.toList();

		return org.springframework.security.core.userdetails.User.withUsername(user.getEmail())
				.password(user.getPasswordHash() == null ? "" : user.getPasswordHash())
				.disabled(!user.isActive())
				.authorities(authorities)
				.build();
	}
}

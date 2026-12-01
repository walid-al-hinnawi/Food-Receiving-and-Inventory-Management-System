class AuthUser {
  const AuthUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.active,
    required this.roles,
  });

  final String id;
  final String username;
  final String displayName;
  final bool active;
  final Set<String> roles;

  bool get isAdmin => roles.contains('ADMIN');

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    username: json['username'] as String,
    displayName: json['displayName'] as String,
    active: json['active'] as bool,
    roles: (json['roles'] as List<dynamic>).cast<String>().toSet(),
  );
}

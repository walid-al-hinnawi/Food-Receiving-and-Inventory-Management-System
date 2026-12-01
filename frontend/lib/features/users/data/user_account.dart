class UserAccount {
  const UserAccount({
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

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
    id: json['id'] as String,
    username: json['username'] as String,
    displayName: json['displayName'] as String,
    active: json['active'] as bool,
    roles: (json['roles'] as List<dynamic>).cast<String>().toSet(),
  );
}

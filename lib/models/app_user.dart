enum UserRole { customer, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final int id;
  final String name;
  final String phone;
  final UserRole role;

  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
        id: m['id'] as int,
        name: m['name'] as String,
        phone: m['phone'] as String,
        role: UserRole.values.byName(m['role'] as String),
      );
}

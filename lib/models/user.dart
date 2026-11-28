import 'user_role.dart';

export 'user_role.dart';

class AppUser {
  final String id; // = uid Firebase
  final String name;
  final String email;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
        id: id,
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] == 'support' ? UserRole.support : UserRole.client,
      );
}
/// The two roles supported by the app.
/// Kept as plain strings ('intern' | 'admin') so they map
/// directly onto the `role` field in Firestore.
class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';
  bool get isIntern => role == 'intern';

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
      };

  factory AppUser.fromMap(Map<String, dynamic> map, String id) => AppUser(
        id: id,
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? '',
        role: map['role'] as String? ?? 'intern',
      );
}

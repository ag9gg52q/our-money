class Household {
  const Household({required this.id, required this.name, this.inviteCode});

  factory Household.fromJson(Map<String, dynamic> json) {
    return Household(
      id: json['id'] as String,
      name: json['name'] as String,
      inviteCode: json['invite_code'] as String?,
    );
  }

  final String id;
  final String name;
  final String? inviteCode;
}

class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.role,
    this.household,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final household = json['household'] as Map<String, dynamic>?;
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      role: json['role'] as String?,
      household: household == null ? null : Household.fromJson(household),
    );
  }

  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? role;
  final Household? household;

  bool get hasRole => role != null;
  bool get isAdmin => role == 'admin';

  String get displayName => firstName.isNotEmpty ? firstName : username;

  @override
  String toString() => 'User($id, $username, rol: $role)';
}

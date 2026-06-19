class User {
  final int id;
  final String email;
  final String username;
  final String role;
  final String? phone;
  final String? address;

  User({required this.id, required this.email, required this.username, required this.role, this.phone, this.address});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      role: json['role'] ?? 'client',
      phone: json['phone'],
      address: json['address'],
    );
  }
}
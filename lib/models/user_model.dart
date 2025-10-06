class User {
  final String id;
  final String username;
  final String email;
  final String password;
  final String role;
  final String nama;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.role,
    required this.nama,
    required this.createdAt,
  });

  // Factory untuk parsing dari JSON aman tanpa backend
  factory User.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return User.empty(); // kalau datanya null
    }

    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? 'user',
      nama: json['nama'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  // Untuk menyimpan ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'role': role,
      'nama': nama,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Tambahkan User kosong
  factory User.empty() {
    return User(
      id: '',
      username: '',
      email: '',
      password: '',
      role: 'user',
      nama: '',
      createdAt: DateTime.now(),
    );
  }

  bool isAdmin() => role == 'admin';
}

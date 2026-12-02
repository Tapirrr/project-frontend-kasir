class UserModel {
  final int id;
  final String name;
  final String username;
  final String email;
  final String role; // 'admin' | 'pegawai'
  final String? phone;
  final String? pin;
  final bool isActive;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    this.phone,
    this.pin,
    this.isActive = true,
    this.createdAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isPegawai => role.toLowerCase() == 'pegawai';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'pegawai',
      phone: json['phone']?.toString(),
      pin: json['pin']?.toString(),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'role': role,
      'phone': phone,
      'pin': pin,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
    };
  }
}

class UserModel {
  final String id;
  final String? fullName;
  final String? address;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? avatarUrl;
  final String? email;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    this.fullName,
    this.address,
    this.gender,
    this.dateOfBirth,
    this.avatarUrl,
    this.email,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['full_name'],
      address: json['address'],
      gender: json['gender'],
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
          : null,
      avatarUrl: json['avatar_url'],
      email: json['email'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'address': address,
    'gender': gender,
    'date_of_birth': dateOfBirth?.toIso8601String().split('T')[0],
    'avatar_url': avatarUrl,
  };

  UserModel copyWith({
    String? fullName,
    String? address,
    String? gender,
    DateTime? dateOfBirth,
    String? avatarUrl,
    String? email,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      email: email ?? this.email,
      createdAt: createdAt,
    );
  }
}
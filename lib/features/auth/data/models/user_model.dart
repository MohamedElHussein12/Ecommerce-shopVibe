import 'package:equatable/equatable.dart';

/// Represents an authenticated or locally registered user profile.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.username,
    this.photoPath,
    this.password,
  });

  final String id;
  final String fullName;
  final String email;
  final String? username;

  /// Can be a remote HTTPS avatar URL (from DummyJSON) or a local picked file path.
  final String? photoPath;

  /// Stored only in the local registered users registry for offline sign-in.
  /// Never included in the active session copy saved to [StorageKeys.currentUser].
  final String? password;

  bool get hasPhoto => photoPath != null && photoPath!.trim().isNotEmpty;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserModel.fromDummyJson(Map<String, dynamic> json) {
    final firstName = (json['firstName'] ?? '').toString().trim();
    final lastName = (json['lastName'] ?? '').toString().trim();
    final combined = '$firstName $lastName'.trim();
    final username = json['username']?.toString();
    return UserModel(
      id: (json['id'] ?? '').toString(),
      fullName: combined.isNotEmpty ? combined : (username ?? 'ShopVibe User'),
      email: (json['email'] ?? '').toString(),
      username: username,
      photoPath: json['image']?.toString(),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      username: json['username']?.toString(),
      photoPath: json['photoPath']?.toString(),
      password: json['password']?.toString(),
    );
  }

  Map<String, dynamic> toJson({bool includePassword = false}) {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      if (username != null) 'username': username,
      if (photoPath != null) 'photoPath': photoPath,
      if (includePassword && password != null) 'password': password,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? username,
    String? photoPath,
    String? password,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      username: username ?? this.username,
      photoPath: photoPath ?? this.photoPath,
      password: password ?? this.password,
    );
  }

  @override
  List<Object?> get props => [id, fullName, email, username, photoPath];
}

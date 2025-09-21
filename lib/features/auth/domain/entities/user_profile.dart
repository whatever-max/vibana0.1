// lib/features/auth/domain/entities/user_profile.dart
import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String id; // This is the profiles.id (auto-generated PK)
  final String authId; // <<--- ADD THIS: This is the profiles.auth_id (links to auth.users)
  final String? fullName;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? role;
  final DateTime? createdAt; // Make DateTime for type safety

  const UserProfile({
    required this.id,
    required this.authId, // <<--- ADD THIS
    this.fullName,
    this.email,
    this.phone,
    this.avatarUrl,
    this.role,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    authId, // <<--- ADD THIS
    fullName,
    email,
    phone,
    avatarUrl,
    role,
    createdAt,
  ];

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      authId: map['auth_id'] as String, // <<--- ADD THIS MAPPING
      fullName: map['full_name'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      role: map['role'] as String?,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'] as String),
    );
  }

  UserProfile copyWith({
    String? id,
    String? authId, // <<--- ADD THIS
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? role,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      authId: authId ?? this.authId, // <<--- ADD THIS
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}


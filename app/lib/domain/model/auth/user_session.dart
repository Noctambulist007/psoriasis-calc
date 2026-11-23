import 'package:app/domain/enum/user/user_role.dart';

class UserSession {
  final String id;
  final String? email;
  final String? phone;
  final String name;
  final UserRole role;
  final String? specialization;
  final String? hospital;
  final String? degrees;
  final String? regNumber;
  final String? bio;
  final String? consultationHours;
  final String? avatarUrl;
  final String accessToken;
  final String? refreshToken;

  const UserSession({
    required this.id,
    this.email,
    this.phone,
    required this.name,
    required this.role,
    this.specialization,
    this.hospital,
    this.degrees,
    this.regNumber,
    this.bio,
    this.consultationHours,
    this.avatarUrl,
    required this.accessToken,
    this.refreshToken,
  });

  UserSession copyWith({
    String? id,
    String? email,
    String? phone,
    String? name,
    UserRole? role,
    String? specialization,
    String? hospital,
    String? degrees,
    String? regNumber,
    String? bio,
    String? consultationHours,
    String? avatarUrl,
    String? accessToken,
    String? refreshToken,
  }) {
    return UserSession(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      hospital: hospital ?? this.hospital,
      degrees: degrees ?? this.degrees,
      regNumber: regNumber ?? this.regNumber,
      bio: bio ?? this.bio,
      consultationHours: consultationHours ?? this.consultationHours,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }
}

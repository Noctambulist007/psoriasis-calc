// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserResponse _$UserResponseFromJson(Map<String, dynamic> json) =>
    _UserResponse(
      id: json['id'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      name: json['name'] as String,
      role: json['role'] as String,
      specialization: json['specialization'] as String?,
      hospital: json['hospital'] as String?,
      degrees: json['degrees'] as String?,
      regNumber: json['regNumber'] as String?,
      bio: json['bio'] as String?,
      consultationHours: json['consultationHours'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );

Map<String, dynamic> _$UserResponseToJson(_UserResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'phone': instance.phone,
      'name': instance.name,
      'role': instance.role,
      'specialization': instance.specialization,
      'hospital': instance.hospital,
      'degrees': instance.degrees,
      'regNumber': instance.regNumber,
      'bio': instance.bio,
      'consultationHours': instance.consultationHours,
      'avatarUrl': instance.avatarUrl,
    };

_LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    _LoginResponse(
      user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String?,
    );

Map<String, dynamic> _$LoginResponseToJson(_LoginResponse instance) =>
    <String, dynamic>{
      'user': instance.user,
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
    };

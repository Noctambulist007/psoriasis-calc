// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_profile_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateProfileRequest _$UpdateProfileRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateProfileRequest(
  name: json['name'] as String?,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  specialization: json['specialization'] as String?,
  hospital: json['hospital'] as String?,
  degrees: json['degrees'] as String?,
  regNumber: json['regNumber'] as String?,
  bio: json['bio'] as String?,
  consultationHours: json['consultationHours'] as String?,
);

Map<String, dynamic> _$UpdateProfileRequestToJson(
  _UpdateProfileRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'phone': instance.phone,
  'email': instance.email,
  'specialization': instance.specialization,
  'hospital': instance.hospital,
  'degrees': instance.degrees,
  'regNumber': instance.regNumber,
  'bio': instance.bio,
  'consultationHours': instance.consultationHours,
};

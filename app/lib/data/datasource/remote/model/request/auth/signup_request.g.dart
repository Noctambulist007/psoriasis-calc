// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signup_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SignupRequest _$SignupRequestFromJson(Map<String, dynamic> json) =>
    _SignupRequest(
      code: json['code'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String,
      password: json['password'] as String,
      email: json['email'] as String?,
      specialization: json['specialization'] as String?,
      hospital: json['hospital'] as String?,
      degrees: json['degrees'] as String?,
      regNumber: json['regNumber'] as String?,
    );

Map<String, dynamic> _$SignupRequestToJson(_SignupRequest instance) =>
    <String, dynamic>{
      'code': instance.code,
      'phone': instance.phone,
      'name': instance.name,
      'password': instance.password,
      'email': instance.email,
      'specialization': instance.specialization,
      'hospital': instance.hospital,
      'degrees': instance.degrees,
      'regNumber': instance.regNumber,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_patient_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreatePatientRequest _$CreatePatientRequestFromJson(
  Map<String, dynamic> json,
) => _CreatePatientRequest(
  name: json['name'] as String,
  mobileNumber: json['mobileNumber'] as String?,
  gender: json['gender'] as String?,
  dateOfBirth: json['dateOfBirth'] as String?,
  category: json['category'] as String?,
  subcategory: json['subcategory'] as String?,
  firstTreatment: json['firstTreatment'] as String?,
  secondTreatment: json['secondTreatment'] as String?,
  additionalTreatments: json['additionalTreatments'],
  notes: json['notes'] as String?,
  previousTreatments: (json['previousTreatments'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$CreatePatientRequestToJson(
  _CreatePatientRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'mobileNumber': instance.mobileNumber,
  'gender': instance.gender,
  'dateOfBirth': instance.dateOfBirth,
  'category': instance.category,
  'subcategory': instance.subcategory,
  'firstTreatment': instance.firstTreatment,
  'secondTreatment': instance.secondTreatment,
  'additionalTreatments': instance.additionalTreatments,
  'notes': instance.notes,
  'previousTreatments': instance.previousTreatments,
};

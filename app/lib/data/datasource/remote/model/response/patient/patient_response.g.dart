// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PatientResponse _$PatientResponseFromJson(Map<String, dynamic> json) =>
    _PatientResponse(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      mobileNumber: json['mobileNumber'] as String?,
      gender: json['gender'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      photoUrl: json['photoUrl'] as String?,
      notes: json['notes'] as String?,
      category: json['category'] as String?,
      subcategory: json['subcategory'] as String?,
      firstTreatment: json['firstTreatment'] as String?,
      secondTreatment: json['secondTreatment'] as String?,
      additionalTreatments: json['additionalTreatments'],
      previousTreatments: (json['previousTreatments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      assessments: (json['assessments'] as List<dynamic>?)
          ?.map((e) => AssessmentResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$PatientResponseToJson(_PatientResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'mobileNumber': instance.mobileNumber,
      'gender': instance.gender,
      'dateOfBirth': instance.dateOfBirth,
      'photoUrl': instance.photoUrl,
      'notes': instance.notes,
      'category': instance.category,
      'subcategory': instance.subcategory,
      'firstTreatment': instance.firstTreatment,
      'secondTreatment': instance.secondTreatment,
      'additionalTreatments': instance.additionalTreatments,
      'previousTreatments': instance.previousTreatments,
      'assessments': instance.assessments,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

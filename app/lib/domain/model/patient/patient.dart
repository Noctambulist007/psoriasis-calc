import 'package:app/domain/model/assessment/assessment_record.dart';

class Patient {
  final String id;
  final String userId;
  final String name;
  final String? mobileNumber;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? photoUrl;
  final String? notes;
  final String? category;
  final String? subcategory;
  final String? firstTreatment;
  final String? secondTreatment;
  final dynamic additionalTreatments;
  final List<String>? previousTreatments;
  final List<AssessmentRecord>? assessments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Patient({
    required this.id,
    required this.userId,
    required this.name,
    this.mobileNumber,
    this.gender,
    this.dateOfBirth,
    this.photoUrl,
    this.notes,
    this.category,
    this.subcategory,
    this.firstTreatment,
    this.secondTreatment,
    this.additionalTreatments,
    this.previousTreatments,
    this.assessments,
    required this.createdAt,
    required this.updatedAt,
  });
}

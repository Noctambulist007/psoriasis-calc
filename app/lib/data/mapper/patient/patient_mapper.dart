import 'package:app/data/datasource/remote/model/response/patient/patient_response.dart';
import 'package:app/data/mapper/assessment/assessment_mapper.dart';
import 'package:app/domain/model/patient/patient.dart';

extension PatientResponseMapper on PatientResponse {
  Patient toPatient() {
    return Patient(
      id: id,
      userId: userId,
      name: name,
      mobileNumber: mobileNumber,
      gender: gender,
      dateOfBirth: dateOfBirth != null ? DateTime.tryParse(dateOfBirth!) : null,
      photoUrl: photoUrl,
      notes: notes,
      category: category,
      subcategory: subcategory,
      firstTreatment: firstTreatment,
      secondTreatment: secondTreatment,
      additionalTreatments: additionalTreatments,
      previousTreatments: previousTreatments,
      assessments: assessments?.map((a) => a.toAssessmentRecord()).toList(),
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
      updatedAt: updatedAt != null ? DateTime.tryParse(updatedAt!) ?? DateTime.now() : DateTime.now(),
    );
  }
}

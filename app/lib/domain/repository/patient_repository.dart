import 'package:app/domain/model/patient/patient.dart';

abstract class PatientRepository {
  Future<List<Patient>> getPatients({String? search});
  Future<Patient> getPatientById({required String id});
  Future<Patient> createPatient({
    required String name,
    String? mobileNumber,
    String? gender,
    DateTime? dateOfBirth,
    String? category,
    String? subcategory,
    String? firstTreatment,
    String? secondTreatment,
    dynamic additionalTreatments,
    String? notes,
    List<String>? previousTreatments,
  });
  Future<Patient> updatePatient({
    required String id,
    String? name,
    String? mobileNumber,
    String? gender,
    DateTime? dateOfBirth,
    String? category,
    String? subcategory,
    String? firstTreatment,
    String? secondTreatment,
    dynamic additionalTreatments,
    String? notes,
    List<String>? previousTreatments,
  });
  Future<void> deletePatient({required String id});
}

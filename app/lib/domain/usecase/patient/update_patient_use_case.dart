import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/repository/patient_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class UpdatePatientUseCase {
  final PatientRepository _patientRepository;

  UpdatePatientUseCase({required PatientRepository patientRepository})
      : _patientRepository = patientRepository;

  Future<Result<Patient>> call({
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
  }) async {
    return await _patientRepository
        .updatePatient(
          id: id,
          name: name,
          mobileNumber: mobileNumber,
          gender: gender,
          dateOfBirth: dateOfBirth,
          category: category,
          subcategory: subcategory,
          firstTreatment: firstTreatment,
          secondTreatment: secondTreatment,
          additionalTreatments: additionalTreatments,
          notes: notes,
          previousTreatments: previousTreatments,
        )
        .then((patient) => Result.success(patient))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

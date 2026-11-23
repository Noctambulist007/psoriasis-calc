import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/repository/patient_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetPatientDetailUseCase {
  final PatientRepository _patientRepository;

  GetPatientDetailUseCase({required PatientRepository patientRepository})
      : _patientRepository = patientRepository;

  Future<Result<Patient>> call(String id) async {
    return await _patientRepository
        .getPatientById(id: id)
        .then((patient) => Result.success(patient))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

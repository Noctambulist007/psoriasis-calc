import 'package:app/domain/repository/patient_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class DeletePatientUseCase {
  final PatientRepository _patientRepository;

  DeletePatientUseCase({required PatientRepository patientRepository})
      : _patientRepository = patientRepository;

  Future<Result<void>> call(String id) async {
    return await _patientRepository
        .deletePatient(id: id)
        .then((_) => const Result.success(null))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

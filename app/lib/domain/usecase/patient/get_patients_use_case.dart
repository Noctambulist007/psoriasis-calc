import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/repository/patient_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetPatientsUseCase {
  final PatientRepository _patientRepository;

  GetPatientsUseCase({required PatientRepository patientRepository})
      : _patientRepository = patientRepository;

  Future<Result<List<Patient>>> call({String? search}) async {
    return await _patientRepository
        .getPatients(search: search)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

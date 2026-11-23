import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class UpdateDoctorProfileUseCase {
  final AuthRepository _authRepository;

  UpdateDoctorProfileUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<UserSession>> call({
    String? name,
    String? phone,
    String? email,
    String? specialization,
    String? hospital,
    String? degrees,
    String? regNumber,
    String? bio,
    String? consultationHours,
  }) async {
    return await _authRepository
        .updateProfile(
          name: name,
          phone: phone,
          email: email,
          specialization: specialization,
          hospital: hospital,
          degrees: degrees,
          regNumber: regNumber,
          bio: bio,
          consultationHours: consultationHours,
        )
        .then((session) => Result.success(session))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

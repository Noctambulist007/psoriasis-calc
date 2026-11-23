import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class RegisterDoctorUseCase {
  final AuthRepository _authRepository;

  RegisterDoctorUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<UserSession>> call({
    required String code,
    required String phone,
    required String name,
    required String password,
    String? email,
    String? specialization,
    String? hospital,
    String? degrees,
    String? regNumber,
  }) async {
    return await _authRepository
        .register(
          code: code,
          phone: phone,
          name: name,
          password: password,
          email: email,
          specialization: specialization,
          hospital: hospital,
          degrees: degrees,
          regNumber: regNumber,
        )
        .then((session) => Result.success(session))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

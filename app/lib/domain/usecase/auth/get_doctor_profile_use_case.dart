import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetDoctorProfileUseCase {
  final AuthRepository _authRepository;

  GetDoctorProfileUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<UserSession>> call() async {
    return await _authRepository
        .getProfile()
        .then((session) => Result.success(session))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

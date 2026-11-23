import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<UserSession>> call({required String identifier, required String password}) async {
    return await _authRepository
        .login(identifier: identifier, password: password)
        .then((session) => Result.success(session))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

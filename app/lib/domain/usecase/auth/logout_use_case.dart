import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class LogoutUseCase {
  final AuthRepository _authRepository;

  LogoutUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<bool>> call() async {
    return await _authRepository
        .logout()
        .then((_) => const Result.success(true))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

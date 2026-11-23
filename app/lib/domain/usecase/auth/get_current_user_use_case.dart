import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  UserSession? call() {
    return _authRepository.getCurrentSession();
  }
}

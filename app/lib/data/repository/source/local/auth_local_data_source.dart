import 'package:app/domain/model/auth/user_session.dart';

abstract class AuthLocalDataSource {
  UserSession? getSession();
  Future<void> saveSession(UserSession session);
  Future<void> clearSession();
}

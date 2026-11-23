import 'dart:io';
import 'package:app/data/datasource/remote/model/request/auth/login_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/signup_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/update_profile_request.dart';
import 'package:app/domain/model/auth/user_session.dart';

abstract class AuthApi {
  Future<UserSession> login(LoginRequest request);
  Future<UserSession> register(SignupRequest request);
  Future<UserSession> getProfile();
  Future<UserSession> updateProfile(UpdateProfileRequest request);
  Future<UserSession> uploadAvatar(File imageFile);
  /// Returns {valid: bool, message: String} from POST /auth/verify-code
  Future<Map<String, dynamic>> verifyCode(String code);
}

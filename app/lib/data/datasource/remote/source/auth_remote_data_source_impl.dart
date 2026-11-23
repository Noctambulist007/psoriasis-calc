import 'dart:io';
import 'package:app/data/datasource/remote/api/auth_api.dart';
import 'package:app/data/datasource/remote/model/request/auth/login_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/signup_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/update_profile_request.dart';
import 'package:app/data/repository/source/remote/auth_remote_data_source.dart';
import 'package:app/domain/model/auth/user_session.dart';

class AuthRemoteDataSourceImpl extends AuthRemoteDataSource {
  final AuthApi _authApi;

  AuthRemoteDataSourceImpl({required AuthApi authApi}) : _authApi = authApi;

  @override
  Future<UserSession> login(LoginRequest request) => _authApi.login(request);

  @override
  Future<UserSession> register(SignupRequest request) => _authApi.register(request);

  @override
  Future<UserSession> getProfile() => _authApi.getProfile();

  @override
  Future<UserSession> updateProfile(UpdateProfileRequest request) => _authApi.updateProfile(request);

  @override
  Future<UserSession> uploadAvatar(File imageFile) => _authApi.uploadAvatar(imageFile);

  @override
  Future<Map<String, dynamic>> verifyCode(String code) => _authApi.verifyCode(code);
}

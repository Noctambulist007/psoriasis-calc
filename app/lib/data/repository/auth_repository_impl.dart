import 'dart:io';
import 'package:app/data/datasource/remote/model/request/auth/login_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/signup_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/update_profile_request.dart';
import 'package:app/data/repository/source/local/auth_local_data_source.dart';
import 'package:app/data/repository/source/remote/auth_remote_data_source.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final AuthLocalDataSource authLocalDataSource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.authLocalDataSource,
  });

  @override
  Future<UserSession> login({required String identifier, required String password}) async {
    final session = await authRemoteDataSource.login(
      LoginRequest(phoneOrEmail: identifier, email: identifier, password: password),
    );
    await authLocalDataSource.saveSession(session);
    return session;
  }

  @override
  Future<UserSession> register({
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
    final session = await authRemoteDataSource.register(
      SignupRequest(
        code: code,
        phone: phone,
        name: name,
        password: password,
        email: email,
        specialization: specialization,
        hospital: hospital,
        degrees: degrees,
        regNumber: regNumber,
      ),
    );
    await authLocalDataSource.saveSession(session);
    return session;
  }

  @override
  Future<UserSession> getProfile() async {
    final profile = await authRemoteDataSource.getProfile();
    final currentSession = authLocalDataSource.getSession();
    final merged = profile.copyWith(accessToken: currentSession?.accessToken ?? '');
    await authLocalDataSource.saveSession(merged);
    return merged;
  }

  @override
  Future<UserSession> updateProfile({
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
    final updated = await authRemoteDataSource.updateProfile(
      UpdateProfileRequest(
        name: name,
        phone: phone,
        email: email,
        specialization: specialization,
        hospital: hospital,
        degrees: degrees,
        regNumber: regNumber,
        bio: bio,
        consultationHours: consultationHours,
      ),
    );
    final currentSession = authLocalDataSource.getSession();
    final merged = updated.copyWith(accessToken: currentSession?.accessToken ?? '');
    await authLocalDataSource.saveSession(merged);
    return merged;
  }

  @override
  Future<UserSession> uploadAvatar(File imageFile) async {
    final updated = await authRemoteDataSource.uploadAvatar(imageFile);
    final currentSession = authLocalDataSource.getSession();
    final merged = updated.copyWith(accessToken: currentSession?.accessToken ?? '');
    await authLocalDataSource.saveSession(merged);
    return merged;
  }

  @override
  Future<void> logout() async {
    await authLocalDataSource.clearSession();
  }

  @override
  UserSession? getCurrentSession() {
    return authLocalDataSource.getSession();
  }

  @override
  bool isLoggedIn() {
    return authLocalDataSource.getSession() != null;
  }
}

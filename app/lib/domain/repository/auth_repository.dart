import 'dart:io';
import 'package:app/domain/model/auth/user_session.dart';

abstract class AuthRepository {
  Future<UserSession> login({required String identifier, required String password});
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
  });
  Future<UserSession> getProfile();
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
  });
  Future<UserSession> uploadAvatar(File imageFile);
  Future<void> logout();
  UserSession? getCurrentSession();
  bool isLoggedIn();
}

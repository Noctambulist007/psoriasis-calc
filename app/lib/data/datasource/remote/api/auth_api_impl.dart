import 'dart:io';
import 'package:dio/dio.dart';
import 'package:app/data/datasource/remote/api/auth_api.dart';
import 'package:app/data/datasource/remote/model/request/auth/login_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/signup_request.dart';
import 'package:app/data/datasource/remote/model/request/auth/update_profile_request.dart';
import 'package:app/data/datasource/remote/model/response/auth/login_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/auth/auth_mapper.dart';
import 'package:app/domain/enum/user/user_role.dart';
import 'package:app/domain/model/auth/user_session.dart';

class AuthApiImpl extends AuthApi {
  final ApiClient _client;
  static const String loginUrl = '/auth/login';
  static const String registerUrl = '/auth/register';
  static const String profileUrl = '/auth/profile';
  static const String avatarUrl = '/auth/avatar';

  AuthApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<UserSession> login(LoginRequest request) async {
    try {
      final response = await _client.post<JSONObject, UserSession>(
        path: loginUrl,
        data: request.toJson(),
        converter: (json) => LoginResponse.fromJson(json).toUserSession(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserSession> register(SignupRequest request) async {
    try {
      final response = await _client.post<JSONObject, UserSession>(
        path: registerUrl,
        data: request.toJson(),
        converter: (json) => LoginResponse.fromJson(json).toUserSession(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserSession> getProfile() async {
    try {
      final response = await _client.get<JSONObject, UserSession>(
        path: profileUrl,
        converter: (json) {
          final user = UserResponse.fromJson(json);
          return UserSession(
            id: user.id,
            email: user.email,
            phone: user.phone,
            name: user.name,
            role: UserRole.fromString(user.role) ?? UserRole.doctor,
            specialization: user.specialization,
            hospital: user.hospital,
            degrees: user.degrees,
            regNumber: user.regNumber,
            bio: user.bio,
            consultationHours: user.consultationHours,
            avatarUrl: user.avatarUrl,
            accessToken: '',
          );
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserSession> updateProfile(UpdateProfileRequest request) async {
    try {
      final response = await _client.put<JSONObject, UserSession>(
        path: profileUrl,
        data: request.toJson(),
        converter: (json) {
          final user = UserResponse.fromJson(json);
          return UserSession(
            id: user.id,
            email: user.email,
            phone: user.phone,
            name: user.name,
            role: UserRole.fromString(user.role) ?? UserRole.doctor,
            specialization: user.specialization,
            hospital: user.hospital,
            degrees: user.degrees,
            regNumber: user.regNumber,
            bio: user.bio,
            consultationHours: user.consultationHours,
            avatarUrl: user.avatarUrl,
            accessToken: '',
          );
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserSession> uploadAvatar(File imageFile) async {
    try {
      final fileName = imageFile.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _client.post<JSONObject, UserSession>(
        path: avatarUrl,
        data: formData,
        converter: (json) {
          final userJson = json['user'] as Map<String, dynamic>? ?? json;
          final user = UserResponse.fromJson(userJson);
          return UserSession(
            id: user.id,
            email: user.email,
            phone: user.phone,
            name: user.name,
            role: UserRole.fromString(user.role) ?? UserRole.doctor,
            specialization: user.specialization,
            hospital: user.hospital,
            degrees: user.degrees,
            regNumber: user.regNumber,
            bio: user.bio,
            consultationHours: user.consultationHours,
            avatarUrl: user.avatarUrl,
            accessToken: '',
          );
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  static const String verifyCodeUrl = '/auth/verify-code';

  @override
  Future<Map<String, dynamic>> verifyCode(String code) async {
    try {
      return await _client.post<JSONObject, Map<String, dynamic>>(
        path: verifyCodeUrl,
        data: {'code': code.trim().toUpperCase()},
        converter: (json) => json,
      );
    } catch (e) {
      rethrow;
    }
  }
}

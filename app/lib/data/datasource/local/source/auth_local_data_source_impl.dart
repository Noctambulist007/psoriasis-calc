import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/data/repository/source/local/auth_local_data_source.dart';
import 'package:app/domain/enum/user/user_role.dart';
import 'package:app/domain/model/auth/user_session.dart';

class AuthLocalDataSourceImpl extends AuthLocalDataSource {
  final SharedPreferences _sharedPref;
  static const _sessionKey = 'auth_user_session';

  AuthLocalDataSourceImpl({required SharedPreferences sharedPref}) : _sharedPref = sharedPref;

  @override
  UserSession? getSession() {
    final rawJson = _sharedPref.getString(_sessionKey);
    if (rawJson == null || rawJson.isEmpty) return null;
    try {
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      return UserSession(
        id: map['id'] ?? '',
        email: map['email'],
        phone: map['phone'],
        name: map['name'] ?? '',
        role: UserRole.fromString(map['role']) ?? UserRole.doctor,
        specialization: map['specialization'],
        hospital: map['hospital'],
        degrees: map['degrees'],
        regNumber: map['regNumber'],
        bio: map['bio'],
        consultationHours: map['consultationHours'],
        avatarUrl: map['avatarUrl'],
        accessToken: map['accessToken'] ?? '',
        refreshToken: map['refreshToken'],
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSession(UserSession session) async {
    final map = {
      'id': session.id,
      'email': session.email,
      'phone': session.phone,
      'name': session.name,
      'role': session.role.name,
      'specialization': session.specialization,
      'hospital': session.hospital,
      'degrees': session.degrees,
      'regNumber': session.regNumber,
      'bio': session.bio,
      'consultationHours': session.consultationHours,
      'avatarUrl': session.avatarUrl,
      'accessToken': session.accessToken,
      'refreshToken': session.refreshToken,
    };
    await _sharedPref.setString(_sessionKey, jsonEncode(map));
  }

  @override
  Future<void> clearSession() async {
    await _sharedPref.remove(_sessionKey);
  }
}

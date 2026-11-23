import 'package:app/data/datasource/remote/model/response/auth/login_response.dart';
import 'package:app/domain/enum/user/user_role.dart';
import 'package:app/domain/model/auth/user_session.dart';

extension LoginResponseMapper on LoginResponse {
  UserSession toUserSession() {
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
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}

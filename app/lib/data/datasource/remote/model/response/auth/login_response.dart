import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_response.freezed.dart';
part 'login_response.g.dart';

@freezed
abstract class UserResponse with _$UserResponse {
  const factory UserResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'phone') String? phone,
    @JsonKey(name: 'name') required String name,
    @JsonKey(name: 'role') required String role,
    @JsonKey(name: 'specialization') String? specialization,
    @JsonKey(name: 'hospital') String? hospital,
    @JsonKey(name: 'degrees') String? degrees,
    @JsonKey(name: 'regNumber') String? regNumber,
    @JsonKey(name: 'bio') String? bio,
    @JsonKey(name: 'consultationHours') String? consultationHours,
    @JsonKey(name: 'avatarUrl') String? avatarUrl,
  }) = _UserResponse;

  factory UserResponse.fromJson(Map<String, dynamic> json) =>
      _$UserResponseFromJson(json);
}

@freezed
abstract class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    @JsonKey(name: 'user') required UserResponse user,
    @JsonKey(name: 'accessToken') required String accessToken,
    @JsonKey(name: 'refreshToken') String? refreshToken,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

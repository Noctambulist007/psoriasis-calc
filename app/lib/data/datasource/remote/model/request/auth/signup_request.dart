import 'package:freezed_annotation/freezed_annotation.dart';

part 'signup_request.freezed.dart';
part 'signup_request.g.dart';

@freezed
abstract class SignupRequest with _$SignupRequest {
  const factory SignupRequest({
    @JsonKey(name: 'code') required String code,
    @JsonKey(name: 'phone') required String phone,
    @JsonKey(name: 'name') required String name,
    @JsonKey(name: 'password') required String password,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'specialization') String? specialization,
    @JsonKey(name: 'hospital') String? hospital,
    @JsonKey(name: 'degrees') String? degrees,
    @JsonKey(name: 'regNumber') String? regNumber,
  }) = _SignupRequest;

  factory SignupRequest.fromJson(Map<String, dynamic> json) =>
      _$SignupRequestFromJson(json);
}

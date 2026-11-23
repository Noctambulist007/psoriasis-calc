import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_profile_request.freezed.dart';
part 'update_profile_request.g.dart';

@freezed
abstract class UpdateProfileRequest with _$UpdateProfileRequest {
  const factory UpdateProfileRequest({
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'phone') String? phone,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'specialization') String? specialization,
    @JsonKey(name: 'hospital') String? hospital,
    @JsonKey(name: 'degrees') String? degrees,
    @JsonKey(name: 'regNumber') String? regNumber,
    @JsonKey(name: 'bio') String? bio,
    @JsonKey(name: 'consultationHours') String? consultationHours,
  }) = _UpdateProfileRequest;

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileRequestFromJson(json);
}

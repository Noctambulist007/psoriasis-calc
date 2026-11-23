import 'package:freezed_annotation/freezed_annotation.dart';

part 'promo_banner_response.freezed.dart';
part 'promo_banner_response.g.dart';

@freezed
abstract class PromoBannerResponse with _$PromoBannerResponse {
  const factory PromoBannerResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'title') @Default('') String title,
    @JsonKey(name: 'subtitle') String? subtitle,
    @JsonKey(name: 'imageUrl') @Default('') String imageUrl,
    @JsonKey(name: 'linkUrl') String? linkUrl,
    @JsonKey(name: 'actionUrl') String? actionUrl,
    @JsonKey(name: 'position') @Default('HERO') String position,
    @JsonKey(name: 'isActive') @Default(true) bool isActive,
    @JsonKey(name: 'order') @Default(0) int? order,
    @JsonKey(name: 'displayOrder') @Default(0) int? displayOrder,
  }) = _PromoBannerResponse;

  factory PromoBannerResponse.fromJson(Map<String, dynamic> json) =>
      _$PromoBannerResponseFromJson(json);
}

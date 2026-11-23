// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_banner_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PromoBannerResponse _$PromoBannerResponseFromJson(Map<String, dynamic> json) =>
    _PromoBannerResponse(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      imageUrl: json['imageUrl'] as String? ?? '',
      linkUrl: json['linkUrl'] as String?,
      actionUrl: json['actionUrl'] as String?,
      position: json['position'] as String? ?? 'HERO',
      isActive: json['isActive'] as bool? ?? true,
      order: (json['order'] as num?)?.toInt() ?? 0,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PromoBannerResponseToJson(
  _PromoBannerResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'imageUrl': instance.imageUrl,
  'linkUrl': instance.linkUrl,
  'actionUrl': instance.actionUrl,
  'position': instance.position,
  'isActive': instance.isActive,
  'order': instance.order,
  'displayOrder': instance.displayOrder,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'score_image_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScoreImageResponse _$ScoreImageResponseFromJson(Map<String, dynamic> json) =>
    _ScoreImageResponse(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      grade: (json['grade'] as num?)?.toInt(),
      imageUrl: json['imageUrl'] as String? ?? '',
      description: json['description'] as String?,
    );

Map<String, dynamic> _$ScoreImageResponseToJson(_ScoreImageResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'category': instance.category,
      'score': instance.score,
      'grade': instance.grade,
      'imageUrl': instance.imageUrl,
      'description': instance.description,
    };

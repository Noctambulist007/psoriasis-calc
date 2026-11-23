// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContentResponse _$ContentResponseFromJson(Map<String, dynamic> json) =>
    _ContentResponse(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      summary: json['summary'] as String?,
      htmlContent: json['htmlContent'] as String?,
      contentHtml: json['contentHtml'] as String?,
      category: json['category'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      readingTimeMinutes: (json['readingTimeMinutes'] as num?)?.toInt() ?? 5,
      isPublished: json['isPublished'] as bool? ?? true,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$ContentResponseToJson(_ContentResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'slug': instance.slug,
      'summary': instance.summary,
      'htmlContent': instance.htmlContent,
      'contentHtml': instance.contentHtml,
      'category': instance.category,
      'coverImageUrl': instance.coverImageUrl,
      'readingTimeMinutes': instance.readingTimeMinutes,
      'isPublished': instance.isPublished,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

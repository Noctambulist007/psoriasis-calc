import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_response.freezed.dart';
part 'content_response.g.dart';

@freezed
abstract class ContentResponse with _$ContentResponse {
  const factory ContentResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'title') @Default('') String title,
    @JsonKey(name: 'slug') @Default('') String slug,
    @JsonKey(name: 'summary') String? summary,
    @JsonKey(name: 'htmlContent') String? htmlContent,
    @JsonKey(name: 'contentHtml') String? contentHtml,
    @JsonKey(name: 'category') String? category,
    @JsonKey(name: 'coverImageUrl') String? coverImageUrl,
    @JsonKey(name: 'readingTimeMinutes') @Default(5) int readingTimeMinutes,
    @JsonKey(name: 'isPublished') @Default(true) bool isPublished,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'updatedAt') String? updatedAt,
  }) = _ContentResponse;

  factory ContentResponse.fromJson(Map<String, dynamic> json) =>
      _$ContentResponseFromJson(json);
}

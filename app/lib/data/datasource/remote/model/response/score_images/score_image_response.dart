import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_image_response.freezed.dart';
part 'score_image_response.g.dart';

@freezed
abstract class ScoreImageResponse with _$ScoreImageResponse {
  const factory ScoreImageResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'title') @Default('') String title,
    @JsonKey(name: 'category') @Default('') String category,
    @JsonKey(name: 'score') @Default(0) int score,
    @JsonKey(name: 'grade') int? grade,
    @JsonKey(name: 'imageUrl') @Default('') String imageUrl,
    @JsonKey(name: 'description') String? description,
  }) = _ScoreImageResponse;

  factory ScoreImageResponse.fromJson(Map<String, dynamic> json) =>
      _$ScoreImageResponseFromJson(json);
}

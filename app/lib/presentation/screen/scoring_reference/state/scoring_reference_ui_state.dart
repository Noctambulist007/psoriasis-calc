import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';

part 'scoring_reference_ui_state.freezed.dart';

@freezed
class ScoringReferenceUiState with _$ScoringReferenceUiState {
  const factory ScoringReferenceUiState.initial() = InitialState;
  const factory ScoringReferenceUiState.loading() = LoadingState;
  const factory ScoringReferenceUiState.success({
    required List<ScoreImageItem> images,
    String? selectedCategory,
  }) = SuccessState;
  const factory ScoringReferenceUiState.error(String message) = ErrorState;
}

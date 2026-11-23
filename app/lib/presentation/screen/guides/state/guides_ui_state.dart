import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/content/medical_guide.dart';

part 'guides_ui_state.freezed.dart';

@freezed
class GuidesUiState with _$GuidesUiState {
  const factory GuidesUiState.initial() = InitialState;
  const factory GuidesUiState.loading() = LoadingState;
  const factory GuidesUiState.success({
    required List<MedicalGuide> guides,
    @Default('') String searchQuery,
    String? selectedCategory,
  }) = SuccessState;
  const factory GuidesUiState.error(String message) = ErrorState;
}

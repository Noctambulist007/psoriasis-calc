import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/content/medical_guide.dart';

part 'guide_detail_ui_state.freezed.dart';

@freezed
abstract class GuideDetailUiState with _$GuideDetailUiState {
  const factory GuideDetailUiState.initial() = _Initial;
  const factory GuideDetailUiState.loading() = _Loading;
  const factory GuideDetailUiState.success(MedicalGuide guide) = _Success;
  const factory GuideDetailUiState.error(String message) = _Error;
}

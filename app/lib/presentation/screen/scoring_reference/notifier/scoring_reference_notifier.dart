import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/usecase/score_images/get_score_images_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/scoring_reference/state/scoring_reference_ui_state.dart';

class ScoringReferenceNotifier extends StateNotifier<ScoringReferenceUiState> {
  ScoringReferenceNotifier() : super(const ScoringReferenceUiState.loading()) {
    fetchImages();
  }

  Future<void> fetchImages({String? category}) async {
    state = const ScoringReferenceUiState.loading();

    final useCase = getIt<GetScoreImagesUseCase>();
    final result = await useCase(category: category);

    state = result.when(
      success: (items) => ScoringReferenceUiState.success(images: items, selectedCategory: category),
      failure: (failure) => ScoringReferenceUiState.error(failure.message),
    );
  }

  void selectCategory(String? category) {
    fetchImages(category: category);
  }
}

import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/usecase/content/get_guide_by_slug_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/presentation/screen/guides/state/guide_detail_ui_state.dart';

class GuideDetailNotifier extends StateNotifier<GuideDetailUiState> {
  final GetGuideBySlugUseCase _getGuideBySlugUseCase;
  final String slug;

  GuideDetailNotifier({
    required GetGuideBySlugUseCase getGuideBySlugUseCase,
    required this.slug,
  })  : _getGuideBySlugUseCase = getGuideBySlugUseCase,
        super(const GuideDetailUiState.initial()) {
    fetchGuide();
  }

  Future<void> fetchGuide() async {
    state = const GuideDetailUiState.loading();
    final result = await _getGuideBySlugUseCase(slug: slug);
    result.when(
      success: (guide) {
        state = GuideDetailUiState.success(guide);
      },
      failure: (failure) {
        state = GuideDetailUiState.error(failure.message);
      },
    );
  }
}

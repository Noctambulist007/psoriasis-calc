import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/usecase/content/get_medical_guides_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/guides/state/guides_ui_state.dart';

class GuidesNotifier extends StateNotifier<GuidesUiState> {
  GuidesNotifier() : super(const GuidesUiState.loading()) {
    fetchGuides();
  }

  Future<void> fetchGuides() async {
    state = const GuidesUiState.loading();

    final useCase = getIt<GetMedicalGuidesUseCase>();
    final result = await useCase(publishedOnly: true);

    state = result.when(
      success: (guides) => GuidesUiState.success(guides: guides),
      failure: (failure) => GuidesUiState.error(failure.message),
    );
  }

  void updateSearch(String query) {
    if (state is SuccessState) {
      final curr = state as SuccessState;
      state = curr.copyWith(searchQuery: query);
    }
  }

  void selectCategory(String? category) {
    if (state is SuccessState) {
      final curr = state as SuccessState;
      state = curr.copyWith(selectedCategory: category == curr.selectedCategory ? null : category);
    }
  }
}

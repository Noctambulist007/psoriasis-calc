import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/usecase/content/get_guide_by_slug_use_case.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/guides/notifier/guide_detail_notifier.dart';
import 'package:app/presentation/screen/guides/notifier/guides_notifier.dart';
import 'package:app/presentation/screen/guides/state/guide_detail_ui_state.dart';
import 'package:app/presentation/screen/guides/state/guides_ui_state.dart';

typedef GuidesNotifierProvider = StateNotifierProvider<GuidesNotifier, GuidesUiState>;

final GuidesNotifierProvider guidesNotifierProvider = StateNotifierProvider(
  (ref) => GuidesNotifier(),
);

final guideDetailNotifierProvider = StateNotifierProvider.family<GuideDetailNotifier, GuideDetailUiState, String>(
  (ref, slug) => GuideDetailNotifier(
    getGuideBySlugUseCase: getIt<GetGuideBySlugUseCase>(),
    slug: slug,
  ),
);

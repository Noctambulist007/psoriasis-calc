import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/scoring_reference/notifier/scoring_reference_notifier.dart';
import 'package:app/presentation/screen/scoring_reference/state/scoring_reference_ui_state.dart';

typedef ScoringReferenceNotifierProvider = StateNotifierProvider<ScoringReferenceNotifier, ScoringReferenceUiState>;

final ScoringReferenceNotifierProvider scoringReferenceNotifierProvider = StateNotifierProvider(
  (ref) => ScoringReferenceNotifier(),
);

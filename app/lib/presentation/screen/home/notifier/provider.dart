import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/home/notifier/home_notifier.dart';
import 'package:app/presentation/screen/home/state/home_ui_state.dart';

typedef HomeNotifierProvider = StateNotifierProvider<HomeNotifier, HomeUiState>;

final HomeNotifierProvider homeNotifierProvider = StateNotifierProvider(
  (ref) => HomeNotifier(),
);

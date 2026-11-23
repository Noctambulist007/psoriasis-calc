import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/calculator/notifier/calculator_notifier.dart';
import 'package:app/presentation/screen/calculator/state/calculator_ui_state.dart';

typedef CalculatorNotifierProvider = StateNotifierProvider<CalculatorNotifier, CalculatorUiState>;

final CalculatorNotifierProvider calculatorNotifierProvider = StateNotifierProvider(
  (ref) => CalculatorNotifier(),
);

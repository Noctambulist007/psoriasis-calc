import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/admin/notifier/admin_notifier.dart';
import 'package:app/presentation/screen/admin/state/admin_ui_state.dart';

typedef AdminNotifierProvider = StateNotifierProvider<AdminNotifier, AdminUiState>;

final AdminNotifierProvider adminNotifierProvider = StateNotifierProvider(
  (ref) => AdminNotifier(),
);

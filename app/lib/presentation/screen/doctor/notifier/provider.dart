import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/doctor/notifier/doctor_notifier.dart';
import 'package:app/presentation/screen/doctor/state/doctor_ui_state.dart';

typedef DoctorNotifierProvider
    = StateNotifierProvider<DoctorNotifier, DoctorUiState>;

final DoctorNotifierProvider doctorNotifierProvider = StateNotifierProvider(
  (ref) => DoctorNotifier(),
);

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';

part 'admin_ui_state.freezed.dart';

@freezed
class AdminUiState with _$AdminUiState {
  const factory AdminUiState.unauthenticated() = UnauthenticatedState;
  const factory AdminUiState.loading() = LoadingState;
  const factory AdminUiState.authenticated({
    required UserSession session,
    required AdminDashboardStats stats,
    required List<Patient> patients,
    required List<AssessmentRecord> assessments,
  }) = AuthenticatedState;
  const factory AdminUiState.error(String message) = ErrorState;
}

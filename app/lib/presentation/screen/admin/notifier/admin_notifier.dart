import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/usecase/admin/get_admin_dashboard_use_case.dart';
import 'package:app/domain/usecase/assessment/get_assessments_use_case.dart';
import 'package:app/domain/usecase/auth/get_current_user_use_case.dart';
import 'package:app/domain/usecase/auth/login_use_case.dart';
import 'package:app/domain/usecase/auth/logout_use_case.dart';
import 'package:app/domain/usecase/patient/get_patients_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/admin/state/admin_ui_state.dart';

class AdminNotifier extends StateNotifier<AdminUiState> {
  AdminNotifier() : super(const AdminUiState.unauthenticated()) {
    checkCurrentSession();
  }

  void checkCurrentSession() {
    final currentSession = getIt<GetCurrentUserUseCase>()();
    if (currentSession != null) {
      loadDashboard(currentSession);
    } else {
      state = const AdminUiState.unauthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = const AdminUiState.loading();

    final loginUseCase = getIt<LoginUseCase>();
    final result = await loginUseCase(identifier: email, password: password);

    result.when(
      success: (session) => loadDashboard(session),
      failure: (failure) => state = AdminUiState.error(failure.message),
    );
  }

  Future<void> loadDashboard(UserSession session) async {
    state = const AdminUiState.loading();

    final statsUseCase = getIt<GetAdminDashboardUseCase>();
    final patientsUseCase = getIt<GetPatientsUseCase>();
    final assessmentsUseCase = getIt<GetAssessmentsUseCase>();

    final statsResult = await statsUseCase();
    final patientsResult = await patientsUseCase();
    final assessmentsResult = await assessmentsUseCase();

    final stats = statsResult.when(
      success: (s) => s,
      failure: (_) => const AdminDashboardStats(
        totalUsers: 1,
        totalPatients: 0,
        totalAssessments: 0,
        totalReports: 0,
        guestSessionsCount: 0,
        averagePasiScore: 0.0,
        averageBsaScore: 0.0,
        topComorbidities: {},
      ),
    );

    state = AdminUiState.authenticated(
      session: session,
      stats: stats,
      patients: patientsResult.when(success: (p) => p, failure: (_) => []),
      assessments: assessmentsResult.when(success: (a) => a, failure: (_) => []),
    );
  }

  Future<void> logout() async {
    await getIt<LogoutUseCase>()();
    state = const AdminUiState.unauthenticated();
  }
}

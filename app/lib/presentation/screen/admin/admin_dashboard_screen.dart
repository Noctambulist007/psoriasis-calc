import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/presentation/common/widget/error_view.dart';
import 'package:app/presentation/common/widget/loading_view.dart';
import 'package:app/presentation/screen/admin/login_dialog.dart';
import 'package:app/presentation/screen/admin/notifier/provider.dart';
import 'package:app/presentation/screen/admin/state/admin_ui_state.dart';
import 'package:app/presentation/theme/color.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Portal & Dashboard'),
        actions: [
          if (state is AuthenticatedState)
            IconButton(
              icon: const Icon(CupertinoIcons.square_arrow_right),
              tooltip: 'Sign Out',
              onPressed: () => ref.read(adminNotifierProvider.notifier).logout(),
            ),
        ],
      ),
      body: state.when(
        unauthenticated: () => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.shield_fill, size: 72, color: AppColors.primaryBlue),
                const SizedBox(height: 16),
                const Text(
                  'Administrative Portal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in with doctor or admin credentials to view platform metrics, patient records, and assessment history.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => LoginDialog.show(context),
                  icon: const Icon(CupertinoIcons.square_arrow_left),
                  label: const Text('Sign In as Admin'),
                ),
              ],
            ),
          ),
        ),
        loading: () => const LoadingView(message: 'Loading admin dashboard data...'),
        error: (message) => ErrorView(
          message: message,
          onRetry: () => ref.read(adminNotifierProvider.notifier).checkCurrentSession(),
        ),
        authenticated: (session, stats, patients, assessments) => _buildDashboardContent(
          session: session,
          stats: stats,
          patients: patients,
          assessments: assessments,
        ),
      ),
    );
  }

  Widget _buildDashboardContent({
    required UserSession session,
    required AdminDashboardStats stats,
    required List<Patient> patients,
    required List<AssessmentRecord> assessments,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Session Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryBlueLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryBlueBorder),
            ),
            child: Row(
              children: [
                const Icon(CupertinoIcons.person_crop_circle_fill, color: AppColors.primaryBlue, size: 36),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
                    Text('${session.email} • Role: ${session.role.name.toUpperCase()}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Dashboard Metrics
          const Text('Usage Metrics & Analytics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.6,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildStatCard('Total Patients', '${stats.totalPatients}', AppColors.primaryBlue),
              _buildStatCard('Total Assessments', '${stats.totalAssessments}', AppColors.accentGreen),
              _buildStatCard('Avg PASI Score', stats.averagePasiScore.toStringAsFixed(1), AppColors.accentPurple),
              _buildStatCard('Guest Sessions', '${stats.guestSessionsCount}', AppColors.accentOrange),
            ],
          ),
          const SizedBox(height: 24),

          // Patients List
          const Text('Registered Patient Records', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (patients.isEmpty)
            const Text('No patient records found.', style: TextStyle(color: AppColors.textMuted))
          else
            ...patients.map((p) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(CupertinoIcons.person_solid)),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      'Gender: ${p.gender ?? "N/A"}${p.previousTreatments != null && p.previousTreatments!.isNotEmpty ? " • Prev Tx: ${p.previousTreatments!.join(', ')}" : ""}',
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

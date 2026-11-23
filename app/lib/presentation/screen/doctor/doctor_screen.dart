import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/screen/doctor/edit_doctor_profile_screen.dart';
import 'package:app/presentation/screen/doctor/widget/doctor_auth_view.dart';
import 'package:app/presentation/screen/main/main_screen.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:app/presentation/screen/doctor/widget/medical_disclaimer_screen.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';
import 'package:app/presentation/util/routes.dart';

class DoctorScreen extends ConsumerStatefulWidget {
  const DoctorScreen({super.key});

  @override
  ConsumerState<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends ConsumerState<DoctorScreen> {
  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(doctorNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: uiState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        unauthenticated: () => const DoctorAuthView(),
        error: (message) => _buildErrorView(message),
        authenticated: (doctor, patients, searchQuery) =>
            _buildAuthenticatedView(doctor, patients),
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(CupertinoIcons.exclamationmark_circle,
                  color: AppColors.severitySevere, size: 48),
              const SizedBox(height: 14),
              const Text(
                'Authentication Error',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  EasyLoading.dismiss();
                  ref.read(mainTabProvider.notifier).state = 0;
                  await ref.read(doctorNotifierProvider.notifier).logout();
                  if (mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, Routes.auth, (route) => false);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Return to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedView(UserSession doctor, List<Patient> patients) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(doctorNotifierProvider.notifier).loadDoctorPortal(doctor);
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // 1. Doctor Profile Hero Card
          _buildDoctorProfileCard(doctor),
          const SizedBox(height: 16),

          // 2. Practice Stats & Patients Directory Shortcut Card
          _buildPracticeStatsCard(doctor, patients),
          const SizedBox(height: 16),

          // 3. Clinical Tools & Regulatory Policies Section
          _buildClinicalComplianceCard(),
          const SizedBox(height: 16),

          // 4. Account Management & Logout
          _buildAccountActionsCard(doctor),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // PRACTICE STATS & DIRECTORY SHORTCUT
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildPracticeStatsCard(UserSession doctor, List<Patient> patients) {
    final int totalPatients = patients.length;
    final int withTreatment = patients.where((p) =>
        (p.firstTreatment != null && p.firstTreatment!.isNotEmpty) ||
        (p.secondTreatment != null && p.secondTreatment!.isNotEmpty)).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Clinical Practice Summary',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Switch to Patients tab (index 2)
                  ref.read(mainTabProvider.notifier).state = 2;
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(CupertinoIcons.chevron_forward, size: 12, color: AppColors.primaryBlue),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryBlueBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(CupertinoIcons.person_2_fill, size: 14, color: AppColors.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            'Active Patients',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$totalPatients',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryBlueBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(CupertinoIcons.bandage_fill, size: 14, color: AppColors.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            'On Treatment',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$withTreatment',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                // Switch to Patients Tab (index 2)
                ref.read(mainTabProvider.notifier).state = 2;
              },
              icon: const Icon(CupertinoIcons.person_crop_circle_badge_checkmark, size: 16),
              label: const Text(
                'Open Patients Directory',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
                side: const BorderSide(color: AppColors.primaryBlueBorder),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CLINICAL COMPLIANCE & LEGAL SECTION
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildClinicalComplianceCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Clinical Governance & Compliance',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
          ),
          _buildMenuTile(
            icon: CupertinoIcons.shield_lefthalf_fill,
            iconColor: AppColors.primaryBlue,
            title: 'Clinical Decision Support Disclaimer',
            subtitle: 'Software classification & clinician responsibility',
            onTap: () => MedicalDisclaimerScreen.open(context, initialTabIndex: 0),
          ),
          const Divider(height: 1, indent: 52),
          _buildMenuTile(
            icon: CupertinoIcons.book_fill,
            iconColor: AppColors.primaryBlue,
            title: 'Scientific Citations & Validation',
            subtitle: 'PASI, BSA, NAPSI peer-reviewed formulas',
            onTap: () => MedicalDisclaimerScreen.open(context, initialTabIndex: 1),
          ),
          const Divider(height: 1, indent: 52),
          _buildMenuTile(
            icon: CupertinoIcons.lock_shield_fill,
            iconColor: const Color(0xFF10B981),
            title: 'Privacy Policy & Data Protection',
            subtitle: 'Clinician and patient data retention principles',
            onTap: () => MedicalDisclaimerScreen.open(context, initialTabIndex: 2),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ACCOUNT ACTIONS CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildAccountActionsCard(UserSession doctor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          _buildMenuTile(
            icon: CupertinoIcons.pencil,
            iconColor: AppColors.primaryBlue,
            title: 'Edit Doctor Profile',
            subtitle: 'Update degrees, specialization, affiliation',
            onTap: () => EditDoctorProfileScreen.open(context, doctor),
          ),
          const Divider(height: 1, indent: 52),
          _buildMenuTile(
            icon: CupertinoIcons.square_arrow_right,
            iconColor: AppColors.severitySevere,
            title: 'Log Out',
            subtitle: 'Securely end session on this device',
            onTap: () async {
              EasyLoading.dismiss();
              ref.read(mainTabProvider.notifier).state = 0;
              await ref.read(doctorNotifierProvider.notifier).logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, Routes.auth, (route) => false);
              }
            },
          ),
          const Divider(height: 1, indent: 52),
          _buildMenuTile(
            icon: CupertinoIcons.trash_circle_fill,
            iconColor: AppColors.severitySevere,
            title: 'Delete Account & Data',
            subtitle: 'Permanently remove clinician and patient records',
            onTap: () => _showDeleteAccountDialog(doctor),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const Icon(CupertinoIcons.chevron_forward, size: 14, color: Color(0xFFCBD5E1)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadAvatar(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  'Change Profile Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Text(
                  'Maximum allowed size is 5 MB. Photos are compressed automatically.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(CupertinoIcons.camera_fill, color: AppColors.primaryBlue, size: 20),
                ),
                title: const Text('Take Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Capture using device camera'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(CupertinoIcons.photo_fill, color: AppColors.primaryBlue, size: 20),
                ),
                title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Select an image file from storage'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 88,
      );

      if (picked == null) return;

      final file = File(picked.path);
      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        EasyLoading.showError('Image size exceeds 5MB limit. Please select a smaller photo.');
        return;
      }

      EasyLoading.show(status: 'Uploading & optimizing profile photo...');

      final error = await ref.read(doctorNotifierProvider.notifier).uploadAvatar(file);
      EasyLoading.dismiss();

      if (error == null) {
        EasyLoading.showSuccess('Profile photo updated successfully!');
      } else {
        EasyLoading.showError(error);
      }
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('Failed to pick or upload image: $e');
    }
  }

  Widget _buildDoctorProfileCard(UserSession doctor) {
    final avatarUrl = doctor.avatarUrl;
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
    final resolvedUrl =
        hasAvatar ? AppConstants.resolveImageUrl(avatarUrl) : null;

    final String displayName = doctor.name.startsWith('Dr.')
        ? doctor.name
        : 'Dr. ${doctor.name}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _pickAndUploadAvatar(context),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: AppColors.primaryBlueLight,
                      backgroundImage:
                          resolvedUrl != null ? NetworkImage(resolvedUrl) : null,
                      child: !hasAvatar
                          ? Text(
                              displayName.replaceFirst('Dr. ', '')[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryBlue,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: const Icon(CupertinoIcons.camera_fill,
                            size: 8, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      doctor.specialization ?? 'Dermatologist & Psoriasis Specialist',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (doctor.degrees != null && doctor.degrees!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        doctor.degrees!,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.pencil_circle_fill,
                    size: 24, color: AppColors.primaryBlue),
                tooltip: 'Edit Profile',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => EditDoctorProfileScreen.open(context, doctor),
              ),
            ],
          ),

          if (doctor.hospital != null && doctor.hospital!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(CupertinoIcons.building_2_fill,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    doctor.hospital!,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 6),

          Row(
            children: [
              if (doctor.phone != null) ...[
                _buildDoctorInfoChip(CupertinoIcons.phone_fill, doctor.phone!),
                const SizedBox(width: 6),
              ],
              if (doctor.regNumber != null && doctor.regNumber!.isNotEmpty)
                _buildDoctorInfoChip(
                    CupertinoIcons.number_square, 'BMDC: ${doctor.regNumber}'),
              const Spacer(),
              GestureDetector(
                onTap: () =>
                    MedicalDisclaimerScreen.open(context, initialTabIndex: 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(CupertinoIcons.shield_fill,
                        size: 11, color: AppColors.primaryBlue),
                    SizedBox(width: 3),
                    Text(
                      'Disclaimer',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () =>
                    MedicalDisclaimerScreen.open(context, initialTabIndex: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(CupertinoIcons.lock_fill,
                        size: 11, color: AppColors.textMuted),
                    SizedBox(width: 3),
                    Text(
                      'Privacy',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: AppColors.primaryBlue),
          const SizedBox(width: 3.5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(UserSession doctor) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(CupertinoIcons.exclamationmark_triangle_fill,
                color: AppColors.severitySevere, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Delete Account & Data',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'In accordance with Google Play Store data protection policies, confirming deletion will permanently erase:',
                style: TextStyle(
                    fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('• Your doctor profile and authentication credentials',
                        style: TextStyle(fontSize: 12, color: Color(0xFF991B1B))),
                    SizedBox(height: 3),
                    Text('• All registered patient records and clinical visits',
                        style: TextStyle(fontSize: 12, color: Color(0xFF991B1B))),
                    SizedBox(height: 3),
                    Text('• Longitudinal 16-week matrix scores & PDF reports',
                        style: TextStyle(fontSize: 12, color: Color(0xFF991B1B))),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Reason for deletion (optional):',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: reasonController,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'e.g. Account closing / No longer needed',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.severitySevere,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Permanently Delete',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      EasyLoading.show(status: 'Processing deletion request...');
      try {
        final dio = GetIt.I<Dio>();
        await dio.post(
          '${AppConstants.baseUrl}auth/request-deletion',
          data: {'reason': reasonController.text.trim()},
        );

        EasyLoading.dismiss();

        if (mounted) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Deletion Request Queued',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text(
                'Your account and patient data deletion request has been registered and queued for permanent purge within 30 days. You will now be logged out.',
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    ref.read(mainTabProvider.notifier).state = 0;
                    await ref.read(doctorNotifierProvider.notifier).logout();
                    if (mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                          context, Routes.auth, (route) => false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        EasyLoading.dismiss();
        EasyLoading.showError('Deletion request failed: $e');
      }
    }
  }
}

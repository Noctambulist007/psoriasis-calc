import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/presentation/common/widget/app_popup_menu.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/screen/doctor/widget/doctor_auth_view.dart';
import 'package:app/presentation/screen/patient/add_patient_screen.dart';
import 'package:app/presentation/screen/patient/edit_patient_screen.dart';
import 'package:app/presentation/screen/patient/patient_detail_screen.dart';
import 'package:app/presentation/theme/color.dart';

class PatientsScreen extends ConsumerStatefulWidget {
  const PatientsScreen({super.key});

  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  final List<String> _categories = [
    'All',
    'Plaque Psoriasis',
    'Guttate Psoriasis',
    'Pustular Psoriasis',
    'Inverse / Flexural Psoriasis',
    'Erythrodermic Psoriasis',
    'Psoriatic Arthritis',
    'Other / Mixed',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    ref.read(doctorNotifierProvider.notifier).refreshPatients(
          search: query.trim().isEmpty ? null : query.trim(),
        );
  }

  Future<void> _confirmDeletePatient(Patient patient) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Patient Record?'),
        content: Text(
          'Are you sure you want to permanently delete patient "${patient.name}"?\n\nThis will also remove their recorded visit history and generated 16-week matrix reports.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.severitySevere,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      EasyLoading.show(status: 'Deleting patient...');
      final success = await ref.read(doctorNotifierProvider.notifier).deletePatient(patient.id);
      EasyLoading.dismiss();
      if (success) {
        EasyLoading.showSuccess('Patient record deleted');
      } else {
        EasyLoading.showError('Failed to delete patient');
      }
    }
  }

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
                'Unable to Load Patients',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => ref.read(doctorNotifierProvider.notifier).refreshPatients(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(CupertinoIcons.arrow_clockwise, size: 16),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedView(UserSession doctor, List<Patient> patients) {
    final filteredPatients = patients.where((p) {
      if (_selectedCategory == null || _selectedCategory == 'All') return true;
      return p.category == _selectedCategory;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(doctorNotifierProvider.notifier)
            .loadDoctorPortal(doctor, search: _searchController.text.trim());
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        children: [
          // 1. Patient Directory Stats Banner
          _buildStatsBanner(patients),
          const SizedBox(height: 16),

          // 2. Directory Header with Add Patient Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Patients Directory',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlueLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryBlueBorder),
                    ),
                    child: Text(
                      '${patients.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final created = await AddPatientScreen.open(context);
                  if (created == true) {
                    ref.read(doctorNotifierProvider.notifier).refreshPatients();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(CupertinoIcons.person_add_solid, size: 16),
                label: const Text('Add Patient',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3. Search Field
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search patients by name or phone...',
              prefixIcon: const Icon(CupertinoIcons.search, size: 20, color: AppColors.textSecondary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(CupertinoIcons.clear_circled_solid, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),

          // 4. Category Filter Chips (Horizontal Scroll)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = (_selectedCategory == null && cat == 'All') ||
                    _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    backgroundColor: Colors.white,
                    selectedColor: AppColors.primaryBlue,
                    side: BorderSide(
                      color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    onSelected: (val) {
                      setState(() {
                        _selectedCategory = cat == 'All' ? null : cat;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // 5. Patient Cards List or Empty State
          if (filteredPatients.isEmpty)
            _buildEmptyPatientsState(patients.isEmpty)
          else
            ...filteredPatients.map((p) => _buildPatientCard(p)),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // STATS BANNER
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildStatsBanner(List<Patient> patients) {
    final int totalPatients = patients.length;
    final int withTreatment = patients.where((p) =>
        (p.firstTreatment != null && p.firstTreatment!.isNotEmpty) ||
        (p.secondTreatment != null && p.secondTreatment!.isNotEmpty)).length;
    final int withCategory = patients.where((p) => p.category != null && p.category!.isNotEmpty).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            label: 'Total Patients',
            value: '$totalPatients',
            icon: CupertinoIcons.person_2_fill,
            color: AppColors.primaryBlue,
          ),
          Container(height: 36, width: 1, color: AppColors.cardBorder),
          _buildStatItem(
            label: 'On Treatment',
            value: '$withTreatment',
            icon: CupertinoIcons.bandage_fill,
            color: AppColors.primaryBlue,
          ),
          Container(height: 36, width: 1, color: AppColors.cardBorder),
          _buildStatItem(
            label: 'Subtypes Categorized',
            value: '$withCategory',
            icon: CupertinoIcons.chart_pie_fill,
            color: AppColors.primaryBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // EMPTY STATE
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEmptyPatientsState(bool isAbsoluteEmpty) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.primaryBlueLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.person_3_fill, size: 36, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 14),
          Text(
            isAbsoluteEmpty ? 'No Patients Registered Yet' : 'No Matching Patients Found',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            isAbsoluteEmpty
                ? 'Register your psoriasis patients to begin tracking longitudinal 16-week matrix sheets and generating PDF reports.'
                : 'Try adjusting your search criteria or selecting a different category filter.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 18),
          if (isAbsoluteEmpty)
            ElevatedButton.icon(
              onPressed: () async {
                final created = await AddPatientScreen.open(context);
                if (created == true) {
                  ref.read(doctorNotifierProvider.notifier).refreshPatients();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(CupertinoIcons.person_add_solid, size: 16),
              label: const Text('Add First Patient', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          else
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
                setState(() => _selectedCategory = null);
              },
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Clear Filters'),
            ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // COMPACT PATIENT CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildPatientCard(Patient patient) {
    final int visitCount = patient.assessments?.length ?? 0;
    final bool hasVisits = visitCount > 0;
    final treatments = <String>[
      if (patient.firstTreatment != null && patient.firstTreatment!.isNotEmpty) patient.firstTreatment!,
      if (patient.secondTreatment != null && patient.secondTreatment!.isNotEmpty) patient.secondTreatment!,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => PatientDetailScreen.open(context, patient.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Row 1: Avatar, Name, Gender Pill, Category Pill, Menu & Arrow
                Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.primaryBlueLight,
                      child: Text(
                        patient.name.isNotEmpty ? patient.name[0].toUpperCase() : 'P',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  patient.name,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (patient.gender != null && patient.gender!.isNotEmpty) ...[
                                const SizedBox(width: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    patient.gender!.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(CupertinoIcons.phone, size: 10, color: AppColors.textMuted),
                              const SizedBox(width: 3),
                              Text(
                                patient.mobileNumber ?? 'No phone',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (patient.category != null && patient.category!.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlueLight,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: AppColors.primaryBlueBorder.withValues(alpha: 0.6)),
                        ),
                        child: Text(
                          patient.category!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    AppPopupMenu<String>(
                      icon: CupertinoIcons.ellipsis_vertical,
                      iconSize: 15,
                      iconColor: AppColors.textMuted,
                      width: 160,
                      onSelected: (val) async {
                        if (val == 'edit') {
                          final updated = await EditPatientScreen.open(context, patient);
                          if (updated == true && mounted) {
                            ref.read(doctorNotifierProvider.notifier).refreshPatients();
                          }
                        } else if (val == 'delete') {
                          _confirmDeletePatient(patient);
                        }
                      },
                      items: const [
                        AppPopupMenuItem(
                          value: 'edit',
                          label: 'Edit Details',
                          icon: CupertinoIcons.pencil,
                          iconColor: AppColors.primaryBlue,
                        ),
                        AppPopupMenuItem(
                          value: 'delete',
                          label: 'Delete Patient',
                          icon: CupertinoIcons.trash,
                          color: AppColors.severitySevere,
                          iconColor: AppColors.severitySevere,
                        ),
                      ],
                    ),
                    const Icon(CupertinoIcons.chevron_forward, size: 14, color: Color(0xFFCBD5E1)),
                  ],
                ),

                // Row 2: Subcategory & Rx Treatment (Single compact row if present)
                if (patient.subcategory != null || treatments.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (patient.subcategory != null && patient.subcategory!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            patient.subcategory!,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (treatments.isNotEmpty)
                        Expanded(
                          child: Text(
                            'Rx: ${treatments.join(", ")}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 6),
                const Divider(height: 1, thickness: 0.5),
                const SizedBox(height: 6),

                // Row 3: Milestone Visits Badge & 16-Week Report Quick Action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: hasVisits ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: hasVisits ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasVisits
                                ? CupertinoIcons.checkmark_alt_circle_fill
                                : CupertinoIcons.clock,
                            size: 11,
                            color: hasVisits ? const Color(0xFF059669) : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            hasVisits ? '$visitCount Milestone Visits' : 'No Visits Recorded',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: hasVisits ? const Color(0xFF047857) : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => PatientDetailScreen.open(context, patient.id),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            '16-Week Report',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(CupertinoIcons.arrow_right, size: 10, color: AppColors.primaryBlue),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

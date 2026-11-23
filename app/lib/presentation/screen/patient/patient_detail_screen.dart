import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/usecase/patient/get_patient_detail_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:app/presentation/screen/patient/edit_patient_screen.dart';
import 'package:app/presentation/common/widget/app_popup_menu.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:table_sticky_headers/table_sticky_headers.dart';

class PatientDetailScreen extends ConsumerStatefulWidget {
  final String patientId;

  const PatientDetailScreen({super.key, required this.patientId});

  static Future<void> open(BuildContext context, String patientId) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: patientId)),
    );
  }

  @override
  ConsumerState<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends ConsumerState<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Patient? _patient;
  bool _isLoading = true;
  bool _isDownloadingPdf = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final patientUseCase = getIt<GetPatientDetailUseCase>();
      final patientRes = await patientUseCase(widget.patientId);

      patientRes.when(
        success: (pat) {
          _patient = pat;
          if (mounted) setState(() => _isLoading = false);
        },
        failure: (failure) {
          if (mounted) {
            setState(() {
              _errorMessage = failure.message;
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _downloadAndSharePdf() async {
    if (_isDownloadingPdf) return;
    setState(() => _isDownloadingPdf = true);

    try {
      final apiClient = getIt<ApiClient>();
      final dir = await getTemporaryDirectory();
      final sanitizedName = (_patient?.name ?? 'patient')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final savePath = '${dir.path}/${sanitizedName}_16week_report.pdf';

      await apiClient.download(
        path: '/reports/patient/${widget.patientId}/download',
        savePath: savePath,
      );

      final file = File(savePath);
      if (await file.exists()) {
        // ignore: deprecated_member_use
        await Share.shareXFiles(
          [XFile(savePath, mimeType: 'application/pdf', name: '${sanitizedName}_16week_report.pdf')],
          text: '${_patient?.name ?? 'Patient'} 16-Week Milestone Report',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download PDF: $e'),
            backgroundColor: AppColors.severitySevere,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingPdf = false);
    }
  }

  Future<void> _confirmDeletePatient() async {
    if (_patient == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Patient Record?'),
        content: Text(
          'Are you sure you want to permanently delete patient "${_patient!.name}"?\n\nThis will also remove their recorded visit history and generated assessment reports.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.severitySevere),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      EasyLoading.show(status: 'Deleting patient...');
      final success = await ref.read(doctorNotifierProvider.notifier).deletePatient(_patient!.id);
      EasyLoading.dismiss();
      if (success) {
        EasyLoading.showSuccess('Patient record deleted');
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        EasyLoading.showError('Failed to delete patient');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _patient?.name ?? 'Patient Evaluation',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 1,
        actions: [
          IconButton(
            icon: _isDownloadingPdf
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(CupertinoIcons.share_up, color: AppColors.primaryBlue),
            tooltip: 'Share 16-Week PDF Report',
            onPressed: _isDownloadingPdf ? null : _downloadAndSharePdf,
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.arrow_clockwise),
            tooltip: 'Refresh',
            onPressed: _fetchData,
          ),
          AppPopupMenu<String>(
            icon: CupertinoIcons.ellipsis_vertical,
            width: 190,
            onSelected: (val) async {
              if (val == 'edit' && _patient != null) {
                final updated = await EditPatientScreen.open(context, _patient!);
                if (updated == true) {
                  _fetchData();
                  ref.read(doctorNotifierProvider.notifier).refreshPatients();
                }
              } else if (val == 'delete' && _patient != null) {
                _confirmDeletePatient();
              }
            },
            items: const [
              AppPopupMenuItem(
                value: 'edit',
                label: 'Edit Patient Details',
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
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : _buildContent(),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () async {
      //     if (_patient == null) return;
      //     final result = await RecordVisitDialog.show(
      //       context,
      //       patientId: _patient!.id,
      //       patientName: _patient!.name,
      //     );
      //     if (result == true) {
      //       _fetchData();
      //       ref.read(doctorNotifierProvider.notifier).refreshPatients();
      //     }
      //   },
      //   backgroundColor: AppColors.primaryBlue,
      //   foregroundColor: Colors.white,
      //   icon: const Icon(CupertinoIcons.plus),
      //   label: const Text('Record Visit Entry', style: TextStyle(fontWeight: FontWeight.bold)),
      // ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.exclamationmark_triangle,
                color: AppColors.severitySevere, size: 48),
            const SizedBox(height: 12),
            Text(_errorMessage ?? 'Failed to load patient profile',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchData,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final patient = _patient!;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Patient Demographics Card
                _buildPatientCard(patient),
                const SizedBox(height: 12),

                // Treatment Regimen Card
                _buildTreatmentCard(patient),
                const SizedBox(height: 12),

                // Quick PDF Download Action Banner
                _buildPdfBanner(patient),
              ],
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverTabBarDelegate(
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryBlue,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primaryBlue,
              indicatorWeight: 3,
              tabs: const [
                Tab(
                  icon: Icon(CupertinoIcons.table, size: 18),
                  text: '16-Week Report Matrix',
                ),
                Tab(
                  icon: Icon(CupertinoIcons.clock_fill, size: 18),
                  text: 'Visit History',
                ),
              ],
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMatrixTab(),
          _buildHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildPatientCard(Patient patient) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryBlueLight,
                child: Text(
                  patient.name.isNotEmpty ? patient.name[0].toUpperCase() : 'P',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gender: ${patient.gender ?? 'Unspecified'}  •  DOB: ${patient.dateOfBirth != null ? "${patient.dateOfBirth!.day}/${patient.dateOfBirth!.month}/${patient.dateOfBirth!.year}" : "N/A"}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    if (patient.mobileNumber != null && patient.mobileNumber!.isNotEmpty)
                      Text(
                        'Phone: ${patient.mobileNumber}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (patient.category != null && patient.category!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primaryBlueBorder),
                  ),
                  child: Text(
                    patient.category!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              if (patient.subcategory != null && patient.subcategory!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cardSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    patient.subcategory!,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentCard(Patient patient) {
    final additional = patient.additionalTreatments ?? [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(CupertinoIcons.bandage, color: AppColors.primaryBlue, size: 18),
              SizedBox(width: 8),
              Text(
                'Prescribed Therapeutic Regimen',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTreatmentRow('First Treatment:', patient.firstTreatment ?? 'Not recorded'),
          if (patient.secondTreatment != null && patient.secondTreatment!.isNotEmpty)
            _buildTreatmentRow('Second Treatment:', patient.secondTreatment!),
          // Display any additional treatments ("can more treatment also")
          if (additional.isNotEmpty)
            ...additional.asMap().entries.map(
                  (e) => _buildTreatmentRow('Treatment #${e.key + 3}:', e.value),
                ),
        ],
      ),
    );
  }

  Widget _buildTreatmentRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfBanner(Patient patient) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryBlueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const Icon(CupertinoIcons.doc_chart, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  '16-Week Longitudinal Report',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Baseline, 4w, 8w, 12w & 16w End Point Analysis',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _isDownloadingPdf ? null : _downloadAndSharePdf,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: _isDownloadingPdf
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(CupertinoIcons.arrow_down_to_line, size: 14),
            label: const Text('PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixTab() {
    final assessments = _patient?.assessments ?? [];

    String derivePga(double pasi) {
      if (pasi == 0) return '0 - Clear';
      if (pasi < 3.0) return '1 - Almost Clear';
      if (pasi < 10.0) return '2 - Mild';
      if (pasi < 20.0) return '3 - Moderate';
      return '4 - Severe';
    }

    String deriveVascular(double pasi) {
      if (pasi == 0) return 'None (normal vessels)';
      if (pasi < 3.0) return 'Minimal / faint vascular dots';
      if (pasi < 10.0) return 'Sparse red dots';
      return 'Regularly distributed dotted vessels';
    }

    String deriveScale(double pasi) {
      if (pasi == 0) return 'None';
      if (pasi < 3.0) return 'Minimal collarette';
      if (pasi < 10.0) return 'Patchy fine scaling';
      return 'Diffuse silvery-white scale';
    }

    String deriveBackground(double pasi) {
      if (pasi == 0) return 'Normal skin color';
      if (pasi < 3.0) return 'Faint pink hue';
      if (pasi < 10.0) return 'Dull pinkish-red background';
      return 'Homogeneous light red background';
    }

    String deriveAdditional(double pasi) {
      if (pasi == 0) return 'None';
      if (pasi < 3.0) return 'Post-inflammatory pigmentary changes';
      if (pasi < 10.0) return 'White halos around capillary loops';
      return 'Auspitz sign positive';
    }

    int deriveDlqi(double pasi) {
      if (pasi == 0) return 0;
      if (pasi < 3.0) return (pasi * 1.0).round().clamp(1, 3);
      if (pasi < 10.0) return (3 + (pasi - 3) * 0.8).round().clamp(1, 10);
      if (pasi < 20.0) return (10 + (pasi - 10) * 0.7).round().clamp(1, 18);
      return (18 + (pasi - 20) * 0.3).round().clamp(1, 30);
    }

    String getValueForMilestone(String visitType, String Function(dynamic a) extractor) {
      final match = assessments.where((a) => a.visitType == visitType).toList();
      if (match.isEmpty) return '—';
      return extractor(match.last);
    }

    final milestoneKeys = ['BASELINE', 'WEEK_4', 'WEEK_8', 'WEEK_12', 'WEEK_16'];

    final milestoneColumns = [
      {'title': 'Baseline', 'subtitle': 'Initial Visit'},
      {'title': '4th Week', 'subtitle': 'Milestone 1'},
      {'title': '8th Week', 'subtitle': 'Milestone 2'},
      {'title': '12th Week', 'subtitle': 'Milestone 3'},
      {'title': '16th Week', 'subtitle': 'End Point Analysis'},
    ];

    final rowDefinitions = [
      {
        'title': 'PASI',
        'subtitle': 'Psoriasis Area Severity Index',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'PGA',
        'subtitle': 'Physician Global Assessment',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'Dermoscopy • Vascular',
        'subtitle': 'Vascular pattern morphology',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'Dermoscopy • Scale',
        'subtitle': 'Surface scale characteristics',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'Dermoscopy • Background',
        'subtitle': 'Erythema background color',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'Dermoscopy • Additional',
        'subtitle': 'Auspitz sign & white halos',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'Any Adverse Effects',
        'subtitle': 'Tolerability & safety notes',
        'color': const Color(0xFFD97706),
      },
      {
        'title': 'DLQI',
        'subtitle': 'Quality of life impact (0-30)',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'BSA (%)',
        'subtitle': 'Body Surface Area affected',
        'color': AppColors.primaryBlue,
      },
      {
        'title': 'NAPSI Total',
        'subtitle': 'Nail psoriasis severity score',
        'color': AppColors.primaryBlue,
      },
    ];

    String getCellValue(int colIdx, int rowIdx) {
      final key = milestoneKeys[colIdx];
      switch (rowIdx) {
        case 0:
          return getValueForMilestone(key, (a) => a.pasiScore.toStringAsFixed(1));
        case 1:
          return getValueForMilestone(key, (a) => (a.pgaScore != null && (a.pgaScore as String).isNotEmpty) ? a.pgaScore : derivePga(a.pasiScore.toDouble()));
        case 2:
          return getValueForMilestone(key, (a) => (a.dermoscopicVascular != null && (a.dermoscopicVascular as String).isNotEmpty) ? a.dermoscopicVascular : deriveVascular(a.pasiScore.toDouble()));
        case 3:
          return getValueForMilestone(key, (a) => (a.dermoscopicScale != null && (a.dermoscopicScale as String).isNotEmpty) ? a.dermoscopicScale : deriveScale(a.pasiScore.toDouble()));
        case 4:
          return getValueForMilestone(key, (a) => (a.dermoscopicBackground != null && (a.dermoscopicBackground as String).isNotEmpty) ? a.dermoscopicBackground : deriveBackground(a.pasiScore.toDouble()));
        case 5:
          return getValueForMilestone(key, (a) => (a.dermoscopicAdditional != null && (a.dermoscopicAdditional as String).isNotEmpty) ? a.dermoscopicAdditional : deriveAdditional(a.pasiScore.toDouble()));
        case 6:
          return getValueForMilestone(key, (a) => a.adverseEffects ?? 'None');
        case 7:
          return getValueForMilestone(key, (a) => a.dlqiScore != null ? '${a.dlqiScore}/30' : '${deriveDlqi(a.pasiScore.toDouble())}/30');
        case 8:
          return getValueForMilestone(key, (a) => '${a.bsaTotal.toStringAsFixed(1)}%');
        case 9:
          return getValueForMilestone(key, (a) => a.napsiTotal.toString());
        default:
          return '—';
      }
    }

    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Clinical Header Banner
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            color: Colors.white,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    CupertinoIcons.square_grid_2x2,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Patient Follow Up Schedule',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '16-Week Longitudinal Milestone Sheet • Pinned Headers',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isDownloadingPdf ? null : _downloadAndSharePdf,
                  icon: _isDownloadingPdf
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(CupertinoIcons.share, size: 14),
                  label: Text(_isDownloadingPdf ? 'Exporting...' : 'PDF Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),

          // Scroll gesture guidance bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: const Color(0xFFEFF6FF),
            child: Row(
              children: const [
                Icon(CupertinoIcons.arrow_right_arrow_left, size: 12, color: AppColors.primaryBlue),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Swipe horizontally across weeks. Parameter column & Week headers stay fixed.',
                    style: TextStyle(fontSize: 11, color: AppColors.primaryBlue, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          // Two-way scrollable matrix with sticky headers
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: StickyHeadersTable(
                    columnsLength: milestoneColumns.length,
                    rowsLength: rowDefinitions.length,
                    cellDimensions: const CellDimensions.fixed(
                      contentCellWidth: 140.0,
                      contentCellHeight: 64.0,
                      stickyLegendWidth: 175.0,
                      stickyLegendHeight: 56.0,
                    ),
                    cellAlignments: const CellAlignments.fixed(
                      contentCellAlignment: Alignment.center,
                      stickyColumnAlignment: Alignment.centerLeft,
                      stickyRowAlignment: Alignment.center,
                      stickyLegendAlignment: Alignment.center,
                    ),
                    legendCell: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F172A),
                        border: Border(
                          right: BorderSide(color: Color(0xFF334155), width: 1.0),
                          bottom: BorderSide(color: Color(0xFF334155), width: 1.0),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.calendar, color: Color(0xFF38BDF8), size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Text(
                                  '18. SCHEDULE',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    letterSpacing: 0.4,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Parameter ↳ Week →',
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    columnsTitleBuilder: (colIdx) {
                      return Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F172A),
                          border: Border(
                            right: BorderSide(color: Color(0xFF334155), width: 0.8),
                            bottom: BorderSide(color: Color(0xFF334155), width: 1.0),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              milestoneColumns[colIdx]['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontSize: 12.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 3),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  milestoneColumns[colIdx]['subtitle'] as String,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    rowsTitleBuilder: (rowIdx) {
                      final isEven = rowIdx % 2 == 0;
                      return Container(
                        decoration: BoxDecoration(
                          color: isEven ? Colors.white : const Color(0xFFF8FAFC),
                          border: const Border(
                            right: BorderSide(color: Color(0xFFCBD5E1), width: 1.0),
                            bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 3.5,
                              height: 24,
                              decoration: BoxDecoration(
                                color: rowDefinitions[rowIdx]['color'] as Color,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    rowDefinitions[rowIdx]['title'] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: Color(0xFF0F172A),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    rowDefinitions[rowIdx]['subtitle'] as String,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: Color(0xFF64748B),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    contentCellBuilder: (colIdx, rowIdx) {
                      final isEven = rowIdx % 2 == 0;
                      final val = getCellValue(colIdx, rowIdx);
                      return Container(
                        decoration: BoxDecoration(
                          color: isEven ? Colors.white : const Color(0xFFFCFDFE),
                          border: const Border(
                            right: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                            bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.8),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        alignment: Alignment.center,
                        child: _buildMatrixCellContent(colIdx, rowIdx, val),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixCellContent(int colIdx, int rowIdx, String val) {
    if (val == '—') {
      return const Text(
        '—',
        style: TextStyle(
          color: Color(0xFF94A3B8),
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      );
    }

    switch (rowIdx) {
      case 0: // PASI
        final score = double.tryParse(val) ?? 0.0;
        final bool isWarning = score > 10.0;
        final Color textCol = isWarning ? const Color(0xFFB45309) : AppColors.primaryBlue;
        final Color bgCol = isWarning ? const Color(0xFFFEF3C7) : AppColors.primaryBlueLight;
        final Color borderCol = isWarning ? const Color(0xFFFDE68A) : AppColors.primaryBlueBorder;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
          decoration: BoxDecoration(
            color: bgCol,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderCol),
          ),
          child: Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: textCol,
              fontSize: 13,
            ),
          ),
        );

      case 1: // PGA
        final bool isWarning = val.contains('Severe') || val.startsWith('4') || val.startsWith('5');
        final Color textCol = isWarning ? const Color(0xFFB45309) : AppColors.primaryBlue;
        final Color bgCol = isWarning ? const Color(0xFFFEF3C7) : AppColors.primaryBlueLight;
        final Color borderCol = isWarning ? const Color(0xFFFDE68A) : AppColors.primaryBlueBorder;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: bgCol,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderCol),
          ),
          child: Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: textCol,
              fontSize: 11.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );

      case 2: // Vascular
      case 3: // Scale
      case 4: // Background
      case 5: // Additional
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            val,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        );

      case 6: // Adverse Effects
        final isNone = val.trim().toLowerCase() == 'none';
        if (isNone) {
          return const Text(
            'None',
            style: TextStyle(
              fontSize: 11.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Text(
            val,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFFB45309),
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );

      case 7: // DLQI
        final int scoreVal = int.tryParse(val.split('/').first) ?? 0;
        final bool isWarning = scoreVal > 10;
        final Color textCol = isWarning ? const Color(0xFFB45309) : AppColors.primaryBlue;
        final Color bgCol = isWarning ? const Color(0xFFFEF3C7) : AppColors.primaryBlueLight;
        final Color borderCol = isWarning ? const Color(0xFFFDE68A) : AppColors.primaryBlueBorder;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: bgCol,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderCol),
          ),
          child: Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: textCol,
              fontSize: 12,
            ),
          ),
        );

      case 8: // BSA
        final numVal = double.tryParse(val.replaceAll('%', '').trim()) ?? 0.0;
        final bool isWarning = numVal > 10.0;
        return Text(
          val,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isWarning ? const Color(0xFFD97706) : AppColors.primaryBlue,
            fontSize: 12.5,
          ),
        );

      case 9: // NAPSI
        return Text(
          val,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
            fontSize: 12.5,
          ),
        );

      default:
        return Text(
          val,
          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  Widget _buildHistoryTab() {
    final assessments = _patient?.assessments ?? [];

    if (assessments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(CupertinoIcons.doc_plaintext, size: 48, color: AppColors.textMuted),
              SizedBox(height: 12),
              Text(
                'No milestone visits recorded yet',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 6),
              Text(
                'Use "+ Record Visit Entry" below to record Baseline or follow-up visits.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: assessments.length,
      itemBuilder: (context, index) {
        final a = assessments[index];
        final visitTypeLabel = {
          'BASELINE': 'Baseline Visit',
          'WEEK_4': '4th Week Follow-up',
          'WEEK_8': '8th Week Follow-up',
          'WEEK_12': '12th Week Follow-up',
          'WEEK_16': '16th Week End Point Analysis',
        }[a.visitType] ?? a.visitType;

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        visitTypeLabel,
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${a.createdAt.day}/${a.createdAt.month}/${a.createdAt.year}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        'PASI Score',
                        a.pasiScore.toStringAsFixed(1),
                        a.pasiScore > 10 ? AppColors.severitySevere : AppColors.severityMild,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        'PGA',
                        a.pgaScore ?? '—',
                        AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        'DLQI',
                        a.dlqiScore != null ? '${a.dlqiScore}/30' : '—',
                        AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (a.dermoscopicVascular != null ||
                    a.dermoscopicScale != null ||
                    a.dermoscopicBackground != null) ...[
                  const Divider(height: 20),
                  const Text('Dermoscopy:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  if (a.dermoscopicVascular != null)
                    Text('• Vascular: ${a.dermoscopicVascular}',
                        style: const TextStyle(fontSize: 12)),
                  if (a.dermoscopicScale != null)
                    Text('• Scale: ${a.dermoscopicScale}', style: const TextStyle(fontSize: 12)),
                  if (a.dermoscopicBackground != null)
                    Text('• Background: ${a.dermoscopicBackground}',
                        style: const TextStyle(fontSize: 12)),
                  if (a.dermoscopicAdditional != null)
                    Text('• Additional: ${a.dermoscopicAdditional}',
                        style: const TextStyle(fontSize: 12)),
                ],
                if (a.adverseEffects != null && a.adverseEffects!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Adverse Effects: ${a.adverseEffects}',
                      style: const TextStyle(fontSize: 12, color: AppColors.severityModerate)),
                ],
                if (a.notes != null && a.notes!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Notes: ${a.notes}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardSubtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}

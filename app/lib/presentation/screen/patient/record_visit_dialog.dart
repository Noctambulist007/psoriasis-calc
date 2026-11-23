import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/usecase/assessment/record_visit_entry_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:app/presentation/common/widget/app_dropdown_field.dart';
import 'package:app/presentation/theme/color.dart';

class RecordVisitDialog extends ConsumerStatefulWidget {
  final String patientId;
  final String patientName;

  const RecordVisitDialog({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String patientId,
    required String patientName,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => RecordVisitDialog(
        patientId: patientId,
        patientName: patientName,
      ),
    );
  }

  @override
  ConsumerState<RecordVisitDialog> createState() => _RecordVisitDialogState();
}

class _RecordVisitDialogState extends ConsumerState<RecordVisitDialog> {
  final _formKey = GlobalKey<FormState>();

  String _visitType = 'BASELINE';
  final DateTime _visitDate = DateTime.now();

  final _pasiController = TextEditingController();
  String? _selectedPga;
  final _vascularController = TextEditingController();
  final _scaleController = TextEditingController();
  final _backgroundController = TextEditingController();
  final _additionalController = TextEditingController();
  final _adverseEffectsController = TextEditingController();
  final _dlqiController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSaving = false;

  final Map<String, String> _milestones = {
    'BASELINE': 'Baseline',
    'WEEK_4': '4th Week',
    'WEEK_8': '8th Week',
    'WEEK_12': '12th Week',
    'WEEK_16': '16th Week (End Point Analysis)',
  };

  final List<String> _pgaOptions = [
    '0 - Clear',
    '1 - Almost Clear',
    '2 - Mild',
    '3 - Moderate',
    '4 - Severe',
    '5 - Very Severe',
  ];

  final List<String> _vascularSuggestions = [
    'Regularly distributed dotted vessels',
    'Globular / Clustered red loops',
    'Linear irregular vessels',
    'Sparse red dots',
    'None',
  ];

  final List<String> _scaleSuggestions = [
    'Diffuse silvery-white scale',
    'Central white scale',
    'Patchy / fine scaling',
    'Peripheral collarette',
    'None',
  ];

  final List<String> _backgroundSuggestions = [
    'Homogeneous light red background',
    'Pinkish-red erythema',
    'Dull red background',
    'Normal skin color',
  ];

  @override
  void dispose() {
    _pasiController.dispose();
    _vascularController.dispose();
    _scaleController.dispose();
    _backgroundController.dispose();
    _additionalController.dispose();
    _adverseEffectsController.dispose();
    _dlqiController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    final pasi = double.tryParse(_pasiController.text.trim()) ?? 0.0;
    final dlqi = int.tryParse(_dlqiController.text.trim());

    final recordUseCase = getIt<RecordVisitEntryUseCase>();
    final result = await recordUseCase(
      patientId: widget.patientId,
      visitType: _visitType,
      visitDate: _visitDate,
      customPasiScore: pasi,
      pgaScore: _selectedPga,
      dermoscopicVascular: _vascularController.text.trim().isEmpty
          ? null
          : _vascularController.text.trim(),
      dermoscopicScale:
          _scaleController.text.trim().isEmpty ? null : _scaleController.text.trim(),
      dermoscopicBackground: _backgroundController.text.trim().isEmpty
          ? null
          : _backgroundController.text.trim(),
      dermoscopicAdditional: _additionalController.text.trim().isEmpty
          ? null
          : _additionalController.text.trim(),
      adverseEffects: _adverseEffectsController.text.trim().isEmpty
          ? 'None'
          : _adverseEffectsController.text.trim(),
      dlqiScore: dlqi,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    setState(() => _isSaving = false);

    result.when(
      success: (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Milestone visit recorded successfully!'),
              backgroundColor: AppColors.severityMild,
            ),
          );
          Navigator.of(context).pop(true);
        }
      },
      failure: (f) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${f.message}'),
              backgroundColor: AppColors.severitySevere,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(CupertinoIcons.waveform_path_badge_plus,
                      color: AppColors.primaryBlue, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Record Milestone Visit',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Patient: ${widget.patientName}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.xmark_circle_fill, color: AppColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const Divider(height: 20),

            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Milestone Interval Dropdown
                      const Text(
                        'Evaluation Milestone *',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      AppDropdownField<String>(
                        value: _visitType,
                        fillColor: AppColors.cardSubtle,
                        items: _milestones.entries
                            .map((e) => DropdownItem<String>(
                                  value: e.key,
                                  child: Text(e.value, style: const TextStyle(fontSize: 13.5)),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => _visitType = val ?? 'BASELINE'),
                      ),

                      const SizedBox(height: 16),
                      // Core Severity Scores (PASI & PGA)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('PASI Score (0 - 72) *',
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _pasiController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. 14.8',
                                    prefixIcon: const Icon(CupertinoIcons.gauge, size: 20),
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10)),
                                    filled: true,
                                    fillColor: AppColors.cardSubtle,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) return 'Required';
                                    final val = double.tryParse(v);
                                    if (val == null || val < 0 || val > 72) {
                                      return '0 to 72';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('PGA Score',
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                const SizedBox(height: 6),
                                AppDropdownField<String>(
                                  value: _selectedPga,
                                  hintText: 'Select PGA',
                                  fillColor: AppColors.cardSubtle,
                                  items: _pgaOptions
                                      .map((p) => DropdownItem<String>(
                                            value: p,
                                            child: Text(p, style: const TextStyle(fontSize: 13.5)),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedPga = val),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      // Dermoscopic Features Section Header
                      Row(
                        children: const [
                          Icon(CupertinoIcons.viewfinder, color: AppColors.primaryBlue, size: 18),
                          SizedBox(width: 6),
                          Text(
                            'Dermoscopic Features',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Vascular & Scale
                      TextFormField(
                        controller: _vascularController,
                        decoration: InputDecoration(
                          labelText: '↳ Vascular Feature',
                          hintText: 'e.g. Regularly distributed dotted vessels',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: _vascularSuggestions.take(3).map((s) => ActionChip(
                          label: Text(s, style: const TextStyle(fontSize: 10)),
                          backgroundColor: AppColors.cardSubtle,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          onPressed: () => _vascularController.text = s,
                        )).toList(),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _scaleController,
                        decoration: InputDecoration(
                          labelText: '↳ Scale',
                          hintText: 'e.g. Diffuse silvery-white scale',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: _scaleSuggestions.take(3).map((s) => ActionChip(
                          label: Text(s, style: const TextStyle(fontSize: 10)),
                          backgroundColor: AppColors.cardSubtle,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          onPressed: () => _scaleController.text = s,
                        )).toList(),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _backgroundController,
                        decoration: InputDecoration(
                          labelText: '↳ Color of Background',
                          hintText: 'e.g. Homogeneous light red background',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: _backgroundSuggestions.take(3).map((s) => ActionChip(
                          label: Text(s, style: const TextStyle(fontSize: 10)),
                          backgroundColor: AppColors.cardSubtle,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          onPressed: () => _backgroundController.text = s,
                        )).toList(),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _additionalController,
                        decoration: InputDecoration(
                          labelText: '↳ Additional Feature',
                          hintText: 'e.g. Auspitz sign, Follicular plug...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),

                      const SizedBox(height: 18),
                      // Adverse Effects & DLQI
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _adverseEffectsController,
                              decoration: InputDecoration(
                                labelText: 'Any Adverse Effects',
                                hintText: 'None / Dry skin / Burning',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _dlqiController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'DLQI (0-30)',
                                hintText: 'e.g. 8',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  final n = int.tryParse(v);
                                  if (n == null || n < 0 || n > 30) return '0-30';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Visit Notes / Treatment Adjustments',
                          hintText: 'Dosage change or tolerance notes...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(height: 20),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Visit Entry',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

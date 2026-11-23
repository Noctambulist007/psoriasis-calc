import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/model/patient/treatment_protocol.dart';
import 'package:app/presentation/screen/patient/widget/treatment_preset_selector.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:app/presentation/common/widget/app_dropdown_field.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/theme/color.dart';

class PatientInfoStep extends ConsumerStatefulWidget {
  final Patient? selectedPatient;
  final String? patientName;
  final String? patientMobile;
  final String? patientGender;
  final String patientCategory;
  final String visitType;
  final List<String> previousTreatments;
  final double? weightKg;
  final double? heightCm;

  const PatientInfoStep({
    super.key,
    this.selectedPatient,
    this.patientName,
    this.patientMobile,
    this.patientGender,
    this.patientCategory = 'Plaque Psoriasis',
    this.visitType = 'BASELINE',
    this.previousTreatments = const [],
    this.weightKg,
    this.heightCm,
  });

  static const List<Map<String, String>> _visitMilestones = [
    {'code': 'BASELINE', 'label': '1st Visit', 'sub': 'Baseline'},
    {'code': 'WEEK_4', 'label': '2nd Visit', 'sub': '4-Wk Follow-up'},
    {'code': 'WEEK_8', 'label': '3rd Visit', 'sub': '8-Wk Follow-up'},
    {'code': 'WEEK_12', 'label': '4th Visit', 'sub': '12-Wk Follow-up'},
    {'code': 'WEEK_16', 'label': '5th Visit', 'sub': '16-Wk Analysis'},
    {'code': 'OTHER', 'label': 'Follow-up', 'sub': 'Routine Visit'},
  ];

  @override
  ConsumerState<PatientInfoStep> createState() => _PatientInfoStepState();
}

class _PatientInfoStepState extends ConsumerState<PatientInfoStep> {
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _subcategoryController;
  late final TextEditingController _firstTreatmentController;
  late final TextEditingController _secondTreatmentController;

  String? _firstPreset;
  String? _secondPreset;
  String? _selectedCategory;
  late String _selectedGender;
  late List<String> _selectedTreatments;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.patientName ?? '');
    _mobileController = TextEditingController(text: widget.patientMobile ?? '');

    String initialCategory = widget.patientCategory;
    String initialSubcategory = '';
    if (initialCategory.contains(' • ')) {
      final parts = initialCategory.split(' • ');
      initialCategory = parts[0];
      initialSubcategory = parts.sublist(1).join(' • ');
    }
    _selectedCategory = TreatmentProtocol.categories.contains(initialCategory)
        ? initialCategory
        : TreatmentProtocol.categories.first;
    _subcategoryController = TextEditingController(text: initialSubcategory);

    String? t1;
    String? t2;
    final List<String> others = [];
    for (final t in widget.previousTreatments) {
      if (t.startsWith('1st: ')) {
        t1 = t.replaceFirst('1st: ', '').trim();
      } else if (t.startsWith('2nd: ')) {
        t2 = t.replaceFirst('2nd: ', '').trim();
      } else {
        others.add(t);
      }
    }
    _firstTreatmentController = TextEditingController(text: t1 ?? '');
    _secondTreatmentController = TextEditingController(text: t2 ?? '');
    _firstPreset = t1;
    _secondPreset = t2;
    _selectedTreatments = others;
    _selectedGender = widget.patientGender ?? 'Male';
  }

  @override
  void didUpdateWidget(PatientInfoStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPatient != widget.selectedPatient && widget.selectedPatient != null) {
      final p = widget.selectedPatient!;
      _nameController.text = p.name;
      _mobileController.text = p.mobileNumber ?? '';
      _selectedGender = p.gender ?? 'Male';
      if (p.category != null && p.category!.isNotEmpty) {
        _selectedCategory = TreatmentProtocol.categories.contains(p.category)
            ? p.category
            : TreatmentProtocol.categories.first;
      }
      if (p.subcategory != null) {
        _subcategoryController.text = p.subcategory!;
      }
      if (p.firstTreatment != null) {
        _firstTreatmentController.text = p.firstTreatment!;
        _firstPreset = p.firstTreatment;
      }
      if (p.secondTreatment != null) {
        _secondTreatmentController.text = p.secondTreatment!;
        _secondPreset = p.secondTreatment;
      }
    }
  }

  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _mobileController.dispose();
    _subcategoryController.dispose();
    _firstTreatmentController.dispose();
    _secondTreatmentController.dispose();
    super.dispose();
  }

  void _debouncedSync() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        _syncToNotifier();
      }
    });
  }

  void _syncToNotifier() {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final t1 = _firstTreatmentController.text.trim();
    final t2 = _secondTreatmentController.text.trim();
    final subcat = _subcategoryController.text.trim();

    final List<String> merged = [];
    if (t1.isNotEmpty) merged.add('1st: $t1');
    if (t2.isNotEmpty) merged.add('2nd: $t2');
    for (final t in _selectedTreatments) {
      if (!t.startsWith('1st:') && !t.startsWith('2nd:')) {
        merged.add(t);
      }
    }

    final cat = _selectedCategory ?? TreatmentProtocol.categories.first;
    final fullCat = subcat.isNotEmpty ? '$cat • $subcat' : cat;

    notifier.updatePatientInfo(
      name: _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : null,
      mobile: _mobileController.text.trim().isNotEmpty ? _mobileController.text.trim() : null,
      gender: _selectedGender,
      category: fullCat,
      previousTreatments: merged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final doctorState = ref.watch(doctorNotifierProvider);

    final isExistingPatient = widget.selectedPatient != null;
    final doctorPatientsCount = doctorState.whenOrNull(
      authenticated: (_, patients, _) => patients.length,
    ) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Top Mode Selector: [+ Create New Patient] vs [Existing Patient]
        StaggeredEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                // Create New Patient Segment
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      notifier.clearSelectedPatient();
                    },
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      curve: AppMotion.standard,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !isExistingPatient ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: !isExistingPatient ? AppColors.softShadow : const [],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.person_badge_plus_fill,
                            size: 16,
                            color: !isExistingPatient ? AppColors.primaryBlue : AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Create New Patient',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: !isExistingPatient ? FontWeight.w800 : FontWeight.w600,
                              color: !isExistingPatient ? AppColors.primaryBlue : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Existing Patient Segment
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      if (!isExistingPatient) {
                        _openPatientSelector(context, ref);
                      }
                    },
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      curve: AppMotion.standard,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isExistingPatient ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: isExistingPatient ? AppColors.softShadow : const [],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.person_2_fill,
                            size: 16,
                            color: isExistingPatient ? AppColors.primaryBlue : AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            doctorPatientsCount > 0
                                ? 'Existing Patient ($doctorPatientsCount)'
                                : 'Existing Patient',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: isExistingPatient ? FontWeight.w800 : FontWeight.w600,
                              color: isExistingPatient ? AppColors.primaryBlue : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // 2. Main Body: Switch between Existing Patient Mode vs New Patient Mode
        if (isExistingPatient) ...[
          // Existing Patient Profile & Visit Selector
          StaggeredEntrance(
            index: 1,
            child: _buildExistingPatientSection(context, ref, widget.selectedPatient!),
          ),
        ] else ...[
          // New Patient Creation Inline Form (Auto 1st Visit / Baseline)
          StaggeredEntrance(
            index: 1,
            child: _buildNewPatientSection(context, ref),
          ),
        ],
      ],
    );
  }

  // =========================================================================
  // NEW PATIENT CREATION SECTION (Directly inside calculator)
  // =========================================================================
  Widget _buildNewPatientSection(BuildContext context, WidgetRef ref) {
    return Card(
      key: const ValueKey('new-patient-form'),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header info & Auto 1st Visit Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(CupertinoIcons.person_add_solid, color: AppColors.primaryBlue, size: 18),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New Patient Clinical Registration',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Enter patient details to automatically register upon calculation',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Automated Visit Milestone Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primaryBlueBorder),
              ),
              child: const Row(
                children: [
                  Icon(CupertinoIcons.calendar, size: 18, color: AppColors.primaryBlue),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ASSESSMENT VISIT MILESTONE',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '1st Visit (Baseline Evaluation)',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.lock_fill, size: 14, color: AppColors.primaryBlue),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Patient Full Name
            const Text(
              'Patient Full Name *',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'e.g. Md Abdullah',
                prefixIcon: const Icon(CupertinoIcons.person, color: AppColors.primaryBlue, size: 18),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
              ),
              onChanged: (_) => _debouncedSync(),
            ),

            const SizedBox(height: 14),

            // Mobile / Phone Number
            const Text(
              'Mobile / Phone Number (Optional)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: 'e.g. 01712345678',
                prefixIcon: const Icon(CupertinoIcons.phone, color: AppColors.primaryBlue, size: 18),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
              ),
              onChanged: (_) => _debouncedSync(),
            ),

            const SizedBox(height: 14),

            // Biological Gender
            const Text(
              'Biological Gender',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              children: ['Male', 'Female', 'Other'].map((gender) {
                final isSelected = _selectedGender == gender;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedGender = gender);
                      _syncToNotifier();
                    },
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      curve: AppMotion.emphasized,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryBlue : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            gender == 'Male'
                                ? Icons.male
                                : gender == 'Female'
                                    ? Icons.female
                                    : Icons.transgender,
                            size: 16,
                            color: isSelected ? Colors.white : AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            gender,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Psoriasis Classification / Category Dropdown
            const Text(
              'Psoriasis Classification / Category *',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            AppDropdownField<String>(
              value: TreatmentProtocol.categories.contains(_selectedCategory)
                  ? _selectedCategory
                  : TreatmentProtocol.categories.first,
              prefixIcon: const Icon(CupertinoIcons.square_stack_3d_up, size: 18, color: AppColors.primaryBlue),
              fillColor: const Color(0xFFF8FAFC),
              borderRadius: 10,
              items: TreatmentProtocol.categories
                  .map((c) => DropdownItem<String>(
                        value: c,
                        child: Text(
                          c,
                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        ),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedCategory = val);
                  _syncToNotifier();
                }
              },
            ),

            const SizedBox(height: 14),

            // Subcategory / Phenotype input
            const Text(
              'Subcategory / Phenotype',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _subcategoryController,
              decoration: InputDecoration(
                hintText: 'e.g. Scalp & palmoplantar, Chronic Plaque...',
                prefixIcon: const Icon(CupertinoIcons.square_list, color: AppColors.primaryBlue, size: 18),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
              ),
              onChanged: (_) => _debouncedSync(),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TreatmentProtocol.subcategories.map((sub) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    label: Text(sub, style: const TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.cardSubtle,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    onPressed: () {
                      setState(() => _subcategoryController.text = sub);
                      _syncToNotifier();
                    },
                  ),
                )).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // Prescribed Treatments Section
            Row(
              children: [
                const Icon(CupertinoIcons.bandage, size: 16, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                const Text(
                  'Treatments & Prescribed Regimen',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Select standard protocol presets or enter customized therapy regimens:',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),

            // First Treatment Preset
            TreatmentPresetSelector(
              label: 'First Treatment Preset',
              hintText: 'Search protocol catalog (e.g. Topical, Biologic)...',
              selectedPreset: _firstPreset,
              onCleared: () {
                setState(() => _firstPreset = null);
                _syncToNotifier();
              },
              onSelected: (item) {
                setState(() {
                  _firstPreset = item.displayText;
                  _firstTreatmentController.text = item.displayText;
                });
                _syncToNotifier();
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _firstTreatmentController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'First Treatment Details',
                hintText: 'e.g. Clobetasol propionate (0.05% cream/ointment) BD',
                prefixIcon: const Icon(CupertinoIcons.doc_text, size: 18, color: AppColors.primaryBlue),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
              ),
              onChanged: (_) => _debouncedSync(),
            ),

            const SizedBox(height: 14),

            // Second Treatment Preset
            TreatmentPresetSelector(
              label: 'Second Treatment Preset',
              hintText: 'Search second therapy preset...',
              selectedPreset: _secondPreset,
              onCleared: () {
                setState(() => _secondPreset = null);
                _syncToNotifier();
              },
              onSelected: (item) {
                setState(() {
                  _secondPreset = item.displayText;
                  _secondTreatmentController.text = item.displayText;
                });
                _syncToNotifier();
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _secondTreatmentController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Second Treatment Details (Optional)',
                hintText: 'e.g. 308 nm excimer laser/light (Device-based treatment)',
                prefixIcon: const Icon(CupertinoIcons.doc_text, size: 18, color: AppColors.primaryBlue),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
              ),
              onChanged: (_) => _debouncedSync(),
            ),

            const SizedBox(height: 18),

            // Previous / Additional Treatment Multi-Select Section
            const Text(
              'Additional Modalities Received',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Select any additional or past therapeutic modalities (multiple choice):',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Topical',
                'Systemic',
                'Biologic',
                'Phototherapy',
                'Other/Supportive',
              ].map((treatment) {
                final isSelected = _selectedTreatments.contains(treatment);
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      if (isSelected) {
                        _selectedTreatments.remove(treatment);
                      } else {
                        _selectedTreatments.add(treatment);
                      }
                    });
                    _syncToNotifier();
                  },
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.emphasized,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryBlueLight : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? CupertinoIcons.checkmark_square_fill : CupertinoIcons.square,
                          size: 15,
                          color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          treatment,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // EXISTING PATIENT PROFILE & VISIT MILESTONE SECTION
  // =========================================================================
  Widget _buildExistingPatientSection(BuildContext context, WidgetRef ref, Patient patient) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final pastAssessments = patient.assessments ?? [];

    String initials = patient.name.trim().isNotEmpty
        ? patient.name.trim().split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase()
        : 'P';

    return Column(
      children: [
        // 1. Patient Profile Summary Card
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primaryBlueBorder, width: 1.5),
          ),
          child: Column(
            children: [
              // Top Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlueLight,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(CupertinoIcons.checkmark_seal_fill, size: 15, color: AppColors.primaryBlue),
                        const SizedBox(width: 6),
                        Text(
                          'REGISTERED PATIENT PROFILE',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => _openPatientSelector(context, ref),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                          ),
                          child: const Text('Switch', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        TextButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            notifier.clearSelectedPatient();
                          },
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          ),
                          child: const Text('Clear', style: TextStyle(color: AppColors.severitySevere, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primaryBlue,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (patient.category != null && patient.category!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlueLight,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppColors.primaryBlueBorder),
                                  ),
                                  child: Text(
                                    patient.category!,
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              if (patient.subcategory != null && patient.subcategory!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFA5D6A7)),
                                  ),
                                  child: Text(
                                    patient.subcategory!,
                                    style: const TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              if (patient.gender != null)
                                Text(patient.gender!, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                              if (patient.mobileNumber != null)
                                Text('• ${patient.mobileNumber}', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                            ],
                          ),
                          if ((patient.firstTreatment != null && patient.firstTreatment!.isNotEmpty) ||
                              (patient.secondTreatment != null && patient.secondTreatment!.isNotEmpty)) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (patient.firstTreatment != null && patient.firstTreatment!.isNotEmpty)
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(CupertinoIcons.bandage_fill, size: 12, color: AppColors.primaryBlue),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text.rich(
                                            TextSpan(
                                              text: '1st Rx: ',
                                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                              children: [
                                                TextSpan(
                                                  text: patient.firstTreatment!,
                                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: AppColors.textPrimary),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (patient.secondTreatment != null && patient.secondTreatment!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(CupertinoIcons.plus_app_fill, size: 12, color: Color(0xFF2E7D32)),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text.rich(
                                            TextSpan(
                                              text: '2nd Rx: ',
                                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                                              children: [
                                                TextSpan(
                                                  text: patient.secondTreatment!,
                                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: AppColors.textPrimary),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          if (patient.previousTreatments != null && patient.previousTreatments!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Prior therapies: ${patient.previousTreatments!.join(", ")}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. Visit Number / Milestone Selector for this Assessment
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Assessment Visit Milestone:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Total Past Visits: ${pastAssessments.length}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Grid/Wrap of Visit Milestone Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PatientInfoStep._visitMilestones.map((m) {
                    final code = m['code']!;
                    final isSelected = widget.visitType == code;

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        notifier.setVisitType(code);
                      },
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.emphasized,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryBlue : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m['label']!,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              m['sub']!,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? Colors.white.withValues(alpha: 0.85) : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // 3. Patient Previous Visits History & Score Progression Summary
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(CupertinoIcons.clock_fill, size: 16, color: AppColors.primaryBlue),
                        SizedBox(width: 6),
                        Text(
                          'Previous Visits & Score History',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (pastAssessments.isNotEmpty)
                      Text(
                        '${pastAssessments.length} recorded',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (pastAssessments.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Column(
                      children: [
                        Icon(CupertinoIcons.doc_plaintext, size: 28, color: AppColors.textMuted),
                        SizedBox(height: 6),
                        Text(
                          'No prior milestone evaluations recorded yet.',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'This assessment will establish the patient\'s Baseline evaluation.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pastAssessments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, idx) {
                      final a = pastAssessments[idx];
                      final milestoneLabel = {
                        'BASELINE': '1st Visit (Baseline)',
                        'WEEK_4': '2nd Visit (Week 4)',
                        'WEEK_8': '3rd Visit (Week 8)',
                        'WEEK_12': '4th Visit (Week 12)',
                        'WEEK_16': '5th Visit (Week 16)',
                      }[a.visitType] ?? a.visitType;

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    milestoneLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${a.createdAt.day}/${a.createdAt.month}/${a.createdAt.year}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            // Score badges
                            _buildScoreBadge('PASI', a.pasiScore.toStringAsFixed(1), AppColors.primaryBlue),
                            const SizedBox(width: 6),
                            _buildScoreBadge('BSA', '${a.bsaTotal.toStringAsFixed(1)}%', AppColors.severityModerate),
                            if (a.napsiTotal > 0) ...[
                              const SizedBox(width: 6),
                              _buildScoreBadge('NAPSI', '${a.napsiTotal}', AppColors.severitySevere),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  // Opens Patient Picker Modal Bottom Sheet
  void _openPatientSelector(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PatientPickerBottomSheet(
        onPatientSelected: (patient) {
          ref.read(calculatorNotifierProvider.notifier).selectPatient(patient);
        },
      ),
    );
  }
}

// Searchable Patient Picker Bottom Sheet
class _PatientPickerBottomSheet extends ConsumerStatefulWidget {
  final ValueChanged<Patient> onPatientSelected;

  const _PatientPickerBottomSheet({
    required this.onPatientSelected,
  });

  @override
  ConsumerState<_PatientPickerBottomSheet> createState() => _PatientPickerBottomSheetState();
}

class _PatientPickerBottomSheetState extends ConsumerState<_PatientPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctorState = ref.watch(doctorNotifierProvider);

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Registered Patient',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Select a patient to record their follow-up evaluation',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.xmark_circle_fill, color: AppColors.textMuted),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by patient name, phone, or category...',
                prefixIcon: const Icon(CupertinoIcons.search, size: 18),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(CupertinoIcons.clear_circled_solid, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
              ),
              onChanged: (val) => setState(() => _query = val.trim().toLowerCase()),
            ),
          ),

          const Divider(height: 1),

          // Patients List
          Expanded(
            child: doctorState.when(
              unauthenticated: () => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(CupertinoIcons.person_crop_circle_badge_exclam,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      const Text(
                        'Doctor Portal Not Logged In',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Log in to your Doctor Account from the Doctor tab to view and select your registered patient roster.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err) => Center(
                child: Text('Error loading patients: $err', style: const TextStyle(color: AppColors.severitySevere)),
              ),
              authenticated: (_, patients, _) {
                final filtered = patients.where((p) {
                  if (_query.isEmpty) return true;
                  final nameMatch = p.name.toLowerCase().contains(_query);
                  final phoneMatch = p.mobileNumber?.toLowerCase().contains(_query) ?? false;
                  final catMatch = p.category?.toLowerCase().contains(_query) ?? false;
                  final subMatch = p.subcategory?.toLowerCase().contains(_query) ?? false;
                  final firstMatch = p.firstTreatment?.toLowerCase().contains(_query) ?? false;
                  final secondMatch = p.secondTreatment?.toLowerCase().contains(_query) ?? false;
                  return nameMatch || phoneMatch || catMatch || subMatch || firstMatch || secondMatch;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(CupertinoIcons.person_3, size: 48, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text(
                            _query.isEmpty ? 'No registered patients yet' : 'No patients found matching "$_query"',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.cardBorder),
                  itemBuilder: (ctx, index) {
                    final p = filtered[index];
                    final pastVisits = p.assessments?.length ?? 0;
                    final initials = p.name.trim().isNotEmpty
                        ? p.name.trim().split(' ').map((part) => part.isNotEmpty ? part[0] : '').take(2).join().toUpperCase()
                        : 'P';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryBlueLight,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                          ),
                          if (p.category != null && p.category!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlueLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p.category!,
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          if (p.subcategory != null && p.subcategory!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p.subcategory!,
                                style: const TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              if (p.gender != null) Text('${p.gender!}  •  ', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                              if (p.mobileNumber != null) Text('${p.mobileNumber}  •  ', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                              Text(
                                pastVisits > 0 ? '$pastVisits visit(s)' : 'Initial baseline',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: pastVisits > 0 ? AppColors.severityMild : AppColors.textMuted,
                                  fontWeight: pastVisits > 0 ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          if (p.firstTreatment != null && p.firstTreatment!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              'Rx: ${p.firstTreatment!}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.primaryBlue, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ],
                      ),
                      trailing: const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.textMuted),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onPatientSelected(p);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/usecase/patient/create_patient_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:app/presentation/common/widget/app_dropdown_field.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/domain/model/patient/treatment_protocol.dart';
import 'package:app/presentation/screen/patient/widget/treatment_preset_selector.dart';
import 'package:app/presentation/theme/color.dart';

class AddPatientScreen extends ConsumerStatefulWidget {
  const AddPatientScreen({super.key});

  static Future<dynamic> open(BuildContext context) {
    return Navigator.of(context).push<dynamic>(
      MaterialPageRoute(builder: (_) => const AddPatientScreen()),
    );
  }

  @override
  ConsumerState<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends ConsumerState<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _notesController = TextEditingController();
  final _firstTreatmentController = TextEditingController();
  final _secondTreatmentController = TextEditingController();

  String? _firstPreset;
  String? _secondPreset;

  String _gender = 'MALE';
  DateTime? _dateOfBirth;

  String? _selectedCategory;
  final _subcategoryController = TextEditingController();

  // Dynamic additional treatments ("can more treatment also")
  final List<TextEditingController> _additionalTreatmentControllers = [];

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _notesController.dispose();
    _firstTreatmentController.dispose();
    _secondTreatmentController.dispose();
    _subcategoryController.dispose();
    for (final c in _additionalTreatmentControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addAdditionalTreatment() {
    setState(() {
      _additionalTreatmentControllers.add(TextEditingController());
    });
  }

  void _removeAdditionalTreatment(int index) {
    setState(() {
      _additionalTreatmentControllers[index].dispose();
      _additionalTreatmentControllers.removeAt(index);
    });
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final additionalTreatments = _additionalTreatmentControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final createUseCase = getIt<CreatePatientUseCase>();
    final result = await createUseCase(
      name: _nameController.text.trim(),
      mobileNumber: _mobileController.text.trim().isEmpty ? null : _mobileController.text.trim(),
      gender: _gender,
      dateOfBirth: _dateOfBirth,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      category: _selectedCategory,
      subcategory: _subcategoryController.text.trim().isEmpty
          ? null
          : _subcategoryController.text.trim(),
      firstTreatment: _firstTreatmentController.text.trim().isEmpty
          ? null
          : _firstTreatmentController.text.trim(),
      secondTreatment: _secondTreatmentController.text.trim().isEmpty
          ? null
          : _secondTreatmentController.text.trim(),
      additionalTreatments: additionalTreatments.isEmpty ? null : additionalTreatments,
    );

    setState(() => _isSubmitting = false);

    result.when(
      success: (patient) {
        ref.read(doctorNotifierProvider.notifier).refreshPatients();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Patient "${patient.name}" created successfully!'),
              backgroundColor: AppColors.severityMild,
            ),
          );
          Navigator.of(context).pop(patient);
        }
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed: ${failure.message}'),
              backgroundColor: AppColors.severitySevere,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register New Patient',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 1,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Patient Basic Info Card
                _buildSectionHeader('Basic Demographics', CupertinoIcons.person_crop_circle),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Patient Full Name *',
                    hintText: 'e.g. John Smith',
                    prefixIcon: const Icon(CupertinoIcons.person, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Mobile Number',
                          hintText: 'e.g. 01711223344',
                          prefixIcon: const Icon(CupertinoIcons.phone, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDob,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: const Icon(CupertinoIcons.calendar, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          child: Text(
                            _dateOfBirth == null
                                ? 'Select Date'
                                : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}',
                            style: TextStyle(
                              color: _dateOfBirth == null ? AppColors.textMuted : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Gender Selector
                Row(
                  children: [
                    const Text('Gender:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'MALE', label: Text('Male')),
                          ButtonSegment(value: 'FEMALE', label: Text('Female')),
                          ButtonSegment(value: 'OTHER', label: Text('Other')),
                        ],
                        selected: {_gender},
                        onSelectionChanged: (val) => setState(() => _gender = val.first),
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                // Clinical Classification Card
                _buildSectionHeader('Clinical Diagnosis & Category', CupertinoIcons.tag),
                const SizedBox(height: 12),
                AppDropdownField<String>(
                  value: _selectedCategory,
                  hintText: 'Select Psoriasis Category',
                  prefixIcon: const Icon(CupertinoIcons.square_stack_3d_up, size: 20, color: AppColors.primaryBlue),
                  fillColor: Colors.white,
                  borderRadius: 12,
                  items: TreatmentProtocol.categories
                      .map((cat) => DropdownItem<String>(
                            value: cat,
                            child: Text(cat, style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary)),
                          ))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _subcategoryController,
                  decoration: InputDecoration(
                    labelText: 'Subcategory / Phenotype',
                    hintText: 'e.g. Scalp & palmoplantar, Chronic Plaque...',
                    prefixIcon: const Icon(CupertinoIcons.square_list, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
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
                          _subcategoryController.text = sub;
                        },
                      ),
                    )).toList(),
                  ),
                ),

                const SizedBox(height: 24),
                // Treatment Regimen Card
                _buildSectionHeader('Treatments & Prescribed Regimen', CupertinoIcons.bandage),
                const SizedBox(height: 8),
                const Text(
                  'Record baseline and concurrent therapeutic modalities from standard protocol catalog',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),

                // First Treatment Preset
                TreatmentPresetSelector(
                  label: 'First Treatment Preset',
                  hintText: 'Search treatment catalog (e.g. Topical, Biologic, Methotrexate)...',
                  selectedPreset: _firstPreset,
                  onCleared: () => setState(() => _firstPreset = null),
                  onSelected: (item) {
                    setState(() {
                      _firstPreset = item.displayText;
                      _firstTreatmentController.text = item.displayText;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _firstTreatmentController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'First Treatment Details *',
                    hintText: 'e.g. Clobetasol propionate (0.05% cream/ointment) BD',
                    prefixIcon: const Icon(CupertinoIcons.doc_text, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Please specify the primary treatment' : null,
                ),
                const SizedBox(height: 18),

                // Second Treatment Preset
                TreatmentPresetSelector(
                  label: 'Second Treatment Preset',
                  hintText: 'Search treatment catalog...',
                  selectedPreset: _secondPreset,
                  onCleared: () => setState(() => _secondPreset = null),
                  onSelected: (item) {
                    setState(() {
                      _secondPreset = item.displayText;
                      _secondTreatmentController.text = item.displayText;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _secondTreatmentController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Second Treatment Details (Optional)',
                    hintText: 'e.g. 308 nm excimer laser/light (Device-based treatment)',
                    prefixIcon: const Icon(CupertinoIcons.doc_text, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                // Dynamic Additional Treatments ("can more treatment also")
                if (_additionalTreatmentControllers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ..._additionalTreatmentControllers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final controller = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: controller,
                              decoration: InputDecoration(
                                labelText: 'Treatment #${index + 3}',
                                hintText: 'Additional therapeutic modality...',
                                prefixIcon: const Icon(CupertinoIcons.plus_circle, size: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(CupertinoIcons.trash, color: AppColors.severitySevere),
                            onPressed: () => _removeAdditionalTreatment(index),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _addAdditionalTreatment,
                  icon: const Icon(CupertinoIcons.plus, size: 18),
                  label: const Text('Add Another Treatment ("More Treatment")'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(color: AppColors.primaryBlueBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                const SizedBox(height: 24),
                _buildSectionHeader('Clinical Notes', CupertinoIcons.doc_text),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Comorbidities, Family History, or Notes',
                    hintText: 'e.g. Psoriatic arthritis, Hypertension, baseline labs normal...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 1,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Save Patient Profile',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

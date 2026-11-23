import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/model/patient/treatment_protocol.dart';
import 'package:app/presentation/screen/patient/widget/treatment_preset_selector.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:app/presentation/common/widget/app_dropdown_field.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/theme/color.dart';

class EditPatientScreen extends ConsumerStatefulWidget {
  final Patient patient;

  const EditPatientScreen({super.key, required this.patient});

  static Future<bool?> open(BuildContext context, Patient patient) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditPatientScreen(patient: patient)),
    );
  }

  @override
  ConsumerState<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends ConsumerState<EditPatientScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _notesController;
  late final TextEditingController _firstTreatmentController;
  late final TextEditingController _secondTreatmentController;
  late final TextEditingController _subcategoryController;

  String? _firstPreset;
  String? _secondPreset;

  late String _gender;
  DateTime? _dateOfBirth;
  String? _selectedCategory;

  final List<TextEditingController> _additionalTreatmentControllers = [];
  bool _isSubmitting = false;

  final List<String> _categories = TreatmentProtocol.categories;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameController = TextEditingController(text: p.name);
    _mobileController = TextEditingController(text: p.mobileNumber ?? '');
    _notesController = TextEditingController(text: p.notes ?? '');
    _firstTreatmentController = TextEditingController(text: p.firstTreatment ?? '');
    _secondTreatmentController = TextEditingController(text: p.secondTreatment ?? '');
    _subcategoryController = TextEditingController(text: p.subcategory ?? '');

    _firstPreset = p.firstTreatment;
    _secondPreset = p.secondTreatment;

    _gender = p.gender ?? 'MALE';
    _dateOfBirth = p.dateOfBirth;
    _selectedCategory = p.category != null && _categories.contains(p.category)
        ? p.category
        : (p.category != null ? 'Other / Mixed' : null);

    if (p.additionalTreatments is List) {
      for (final t in p.additionalTreatments as List) {
        if (t != null && t.toString().trim().isNotEmpty) {
          _additionalTreatmentControllers.add(TextEditingController(text: t.toString().trim()));
        }
      }
    }
  }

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
      initialDate: _dateOfBirth ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select Patient Date of Birth',
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    EasyLoading.show(status: 'Updating patient...');

    final additionalTreatments = _additionalTreatmentControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final success = await ref.read(doctorNotifierProvider.notifier).updatePatient(
          id: widget.patient.id,
          name: _nameController.text.trim(),
          mobileNumber: _mobileController.text.trim().isEmpty ? null : _mobileController.text.trim(),
          gender: _gender,
          dateOfBirth: _dateOfBirth,
          category: _selectedCategory,
          subcategory: _subcategoryController.text.trim().isEmpty ? null : _subcategoryController.text.trim(),
          firstTreatment: _firstTreatmentController.text.trim().isEmpty ? null : _firstTreatmentController.text.trim(),
          secondTreatment: _secondTreatmentController.text.trim().isEmpty ? null : _secondTreatmentController.text.trim(),
          additionalTreatments: additionalTreatments.isEmpty ? null : additionalTreatments,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

    EasyLoading.dismiss();
    setState(() => _isSubmitting = false);

    if (success) {
      EasyLoading.showSuccess('Patient details updated!');
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      EasyLoading.showError('Failed to update patient. Please check network.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Patient Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlue),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 60),
          children: [
            // Section 1: Demographics
            _buildSectionHeader('Patient Demographics', CupertinoIcons.person_crop_circle_fill),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextRow(
                controller: _nameController,
                label: 'Patient Full Name',
                hint: 'e.g. John Doe',
                icon: CupertinoIcons.person,
                required: true,
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Patient name is required' : null,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextRow(
                controller: _mobileController,
                label: 'Mobile / Phone Number',
                hint: 'e.g. 01712345678',
                icon: CupertinoIcons.phone,
                keyboardType: TextInputType.phone,
              ),
              const Divider(height: 1, indent: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.person_2, size: 20, color: AppColors.textMuted),
                    const SizedBox(width: 14),
                    const Text(
                      'Gender',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'MALE', label: Text('Male')),
                        ButtonSegment(value: 'FEMALE', label: Text('Female')),
                        ButtonSegment(value: 'OTHER', label: Text('Other')),
                      ],
                      selected: {_gender},
                      onSelectionChanged: (set) => setState(() => _gender = set.first),
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 48),
              InkWell(
                onTap: _pickDob,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(CupertinoIcons.calendar, size: 20, color: AppColors.textMuted),
                      const SizedBox(width: 14),
                      const Text(
                        'Date of Birth',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _dateOfBirth != null
                            ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                            : 'Select Date',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _dateOfBirth != null
                              ? AppColors.primaryBlue
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(CupertinoIcons.chevron_right, size: 14, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 22),

            // Section 2: Clinical Category
            _buildSectionHeader('Clinical Diagnosis & Type', CupertinoIcons.waveform_path_badge_plus),
            const SizedBox(height: 10),
            _buildCard([
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Psoriasis Classification / Category',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AppDropdownField<String>(
                      value: _selectedCategory,
                      hintText: 'Select clinical category',
                      items: _categories
                          .map((c) => DropdownItem<String>(
                                value: c,
                                child: Text(c, style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary)),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 14),
              _buildTextRow(
                controller: _subcategoryController,
                label: 'Subcategory / Phenotype Description',
                hint: 'e.g. Scalp & palmoplantar, Corticosteroid, TNF inhibitor',
                icon: CupertinoIcons.tag,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12, top: 4),
                child: SingleChildScrollView(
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
              ),
            ]),
            const SizedBox(height: 22),

            // Section 3: Treatments Prescribed
            _buildSectionHeader('Treatment Regimen & Protocol Presets', CupertinoIcons.capsule_fill),
            const SizedBox(height: 10),
            _buildCard([
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'First Treatment Details *',
                        hintText: 'e.g. Clobetasol propionate (0.05% cream/ointment) BD',
                        prefixIcon: const Icon(CupertinoIcons.doc_text, size: 18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Second Treatment Details (Optional)',
                        hintText: 'e.g. 308 nm excimer laser/light (Device-based treatment)',
                        prefixIcon: const Icon(CupertinoIcons.doc_text, size: 18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              if (_additionalTreatmentControllers.isNotEmpty) ...[
                const Divider(height: 1, indent: 48),
                for (int i = 0; i < _additionalTreatmentControllers.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      children: [
                        const Icon(CupertinoIcons.plus_circle_fill, size: 18, color: AppColors.primaryBlue),
                        const SizedBox(width: 14),
                        Expanded(
                          child: TextFormField(
                            controller: _additionalTreatmentControllers[i],
                            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              labelText: 'Additional Treatment #${i + 1}',
                              labelStyle: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              hintText: 'e.g. Biologic therapy, Phototherapy...',
                              hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                              isDense: true,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(CupertinoIcons.trash, size: 16, color: AppColors.severitySevere),
                          onPressed: () => _removeAdditionalTreatment(i),
                        ),
                      ],
                    ),
                  ),
                  if (i < _additionalTreatmentControllers.length - 1)
                    const Divider(height: 1, indent: 48),
                ],
              ],
              const Divider(height: 1, indent: 14),
              InkWell(
                onTap: _addAdditionalTreatment,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(CupertinoIcons.add_circled, size: 18, color: AppColors.primaryBlue),
                      SizedBox(width: 10),
                      Text(
                        '+ Add Another Treatment',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 22),

            // Section 4: Clinical Notes
            _buildSectionHeader('Clinical Notes', CupertinoIcons.doc_plaintext),
            const SizedBox(height: 10),
            _buildCard([
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Enter clinical history, known drug allergies, or comorbidities...',
                    hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.all(14),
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
                ),
              ),
            ]),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(CupertinoIcons.checkmark_alt, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Save Patient Details',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primaryBlue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextRow({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (required)
                      const Text(
                        ' *',
                        style: TextStyle(
                          color: AppColors.severitySevere,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: controller,
                  validator: validator,
                  keyboardType: keyboardType,
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    isDense: false,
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
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.severitySevere),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.severitySevere, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

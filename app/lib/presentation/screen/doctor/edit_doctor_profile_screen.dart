import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

class EditDoctorProfileScreen extends ConsumerStatefulWidget {
  final UserSession doctor;

  const EditDoctorProfileScreen({
    super.key,
    required this.doctor,
  });

  static Future<bool?> open(BuildContext context, UserSession doctor) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditDoctorProfileScreen(doctor: doctor),
      ),
    );
  }

  @override
  ConsumerState<EditDoctorProfileScreen> createState() => _EditDoctorProfileScreenState();
}

class _EditDoctorProfileScreenState extends ConsumerState<EditDoctorProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _specializationController;
  late final TextEditingController _hospitalController;
  late final TextEditingController _degreesController;
  late final TextEditingController _regNumberController;
  late final TextEditingController _bioController;
  late final TextEditingController _consultationHoursController;

  bool _isSaving = false;
  String? _avatarUrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _avatarUrl = widget.doctor.avatarUrl;
    _nameController = TextEditingController(text: widget.doctor.name);
    _phoneController = TextEditingController(text: widget.doctor.phone ?? '');
    _emailController = TextEditingController(text: widget.doctor.email ?? '');
    _specializationController = TextEditingController(text: widget.doctor.specialization ?? '');
    _hospitalController = TextEditingController(text: widget.doctor.hospital ?? '');
    _degreesController = TextEditingController(text: widget.doctor.degrees ?? '');
    _regNumberController = TextEditingController(text: widget.doctor.regNumber ?? '');
    _bioController = TextEditingController(text: widget.doctor.bio ?? '');
    _consultationHoursController = TextEditingController(text: widget.doctor.consultationHours ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _specializationController.dispose();
    _hospitalController.dispose();
    _degreesController.dispose();
    _regNumberController.dispose();
    _bioController.dispose();
    _consultationHoursController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    EasyLoading.show(status: 'Saving profile...');

    final success = await ref.read(doctorNotifierProvider.notifier).updateProfile(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          specialization: _specializationController.text.trim().isEmpty
              ? null
              : _specializationController.text.trim(),
          hospital: _hospitalController.text.trim().isEmpty
              ? null
              : _hospitalController.text.trim(),
          degrees: _degreesController.text.trim().isEmpty
              ? null
              : _degreesController.text.trim(),
          regNumber: _regNumberController.text.trim().isEmpty
              ? null
              : _regNumberController.text.trim(),
          bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
          consultationHours: _consultationHoursController.text.trim().isEmpty
              ? null
              : _consultationHoursController.text.trim(),
        );

    EasyLoading.dismiss();
    setState(() => _isSaving = false);

    if (success) {
      EasyLoading.showSuccess('Profile updated successfully!');
      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      EasyLoading.showError('Failed to update profile. Please try again.');
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(CupertinoIcons.camera_fill, color: AppColors.primaryBlue, size: 20),
                ),
                title: const Text('Take a Photo'),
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
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked == null) return;

      final file = File(picked.path);
      final fileSize = await file.length();
      if (fileSize > 5 * 1024 * 1024) {
        EasyLoading.showError('Image size exceeds 5MB limit.');
        return;
      }

      EasyLoading.show(status: 'Uploading photo...');
      final error = await ref.read(doctorNotifierProvider.notifier).uploadAvatar(file);

      if (error == null) {
        EasyLoading.showSuccess('Photo updated!');
        ref.read(doctorNotifierProvider).whenOrNull(
          authenticated: (updatedDoctor, _, _) {
            setState(() {
              _avatarUrl = updatedDoctor.avatarUrl;
            });
          },
        );
      } else {
        EasyLoading.showError(error);
      }
    } catch (e) {
      EasyLoading.showError('Failed to pick photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Doctor Profile',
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
            onPressed: _isSaving ? null : _handleSave,
            child: _isSaving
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
            // Avatar picker card
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  GestureDetector(
                    onTap: _pickAndUploadPhoto,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryBlue, width: 2.5),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.primaryBlueLight,
                        backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                            ? NetworkImage(AppConstants.resolveImageUrl(_avatarUrl!))
                            : null,
                        child: _avatarUrl == null || _avatarUrl!.isEmpty
                            ? Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text[0].toUpperCase()
                                    : 'D',
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryBlue,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _pickAndUploadPhoto,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(CupertinoIcons.camera_fill, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: _pickAndUploadPhoto,
                icon: const Icon(CupertinoIcons.photo_camera, size: 16, color: AppColors.primaryBlue),
                label: const Text('Change Photo', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 20),

            // Section 1: Basic Information
            _buildSectionHeader('Basic Information', CupertinoIcons.person_fill),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextField(
                controller: _nameController,
                label: 'Doctor Full Name',
                hint: 'e.g. Prof. Dr. John Doe',
                icon: CupertinoIcons.person,
                required: true,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Doctor name is required';
                  return null;
                },
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone / Mobile Number',
                hint: 'e.g. 01712345678',
                icon: CupertinoIcons.phone,
                keyboardType: TextInputType.phone,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                hint: 'e.g. doctor@hospital.com',
                icon: CupertinoIcons.mail,
                keyboardType: TextInputType.emailAddress,
              ),
            ]),
            const SizedBox(height: 22),

            // Section 2: Clinical Qualifications & Registry
            _buildSectionHeader('Qualifications & Registry', CupertinoIcons.doc_text_fill),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextField(
                controller: _specializationController,
                label: 'Specialization',
                hint: 'e.g. Dermatologist & Venereologist',
                icon: CupertinoIcons.star,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _degreesController,
                label: 'Degrees & Qualifications',
                hint: 'e.g. MBBS, FCPS, DDV',
                icon: CupertinoIcons.bookmark,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _regNumberController,
                label: 'BMDC Registration Number',
                hint: 'e.g. A-12345',
                icon: CupertinoIcons.number,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _hospitalController,
                label: 'Primary Hospital / Institute',
                hint: 'e.g. Dhaka Medical College Hospital',
                icon: CupertinoIcons.building_2_fill,
              ),
            ]),
            const SizedBox(height: 22),

            // Section 3: Chamber Details & Bio
            _buildSectionHeader('Chamber & Practice Details', CupertinoIcons.clock_fill),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextField(
                controller: _consultationHoursController,
                label: 'Consultation Hours / Days',
                hint: 'e.g. 5:00 PM - 9:00 PM (Sat - Thu)',
                icon: CupertinoIcons.time,
              ),
              const Divider(height: 1, indent: 48),
              _buildTextField(
                controller: _bioController,
                label: 'Clinical Bio / Chamber Note',
                hint: 'Short clinical note for reports...',
                icon: CupertinoIcons.text_quote,
                maxLines: 3,
              ),
            ]),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
              ),
              child: _isSaving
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
                          'Save Profile Changes',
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    TextInputType? keyboardType,
    int maxLines = 1,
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
                  maxLines: maxLines,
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

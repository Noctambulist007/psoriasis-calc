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

class EditDoctorProfileDialog extends ConsumerStatefulWidget {
  final UserSession doctor;

  const EditDoctorProfileDialog({
    super.key,
    required this.doctor,
  });

  static Future<bool?> show(BuildContext context, UserSession doctor) {
    return showDialog<bool>(
      context: context,
      builder: (_) => EditDoctorProfileDialog(doctor: doctor),
    );
  }

  @override
  ConsumerState<EditDoctorProfileDialog> createState() => _EditDoctorProfileDialogState();
}

class _EditDoctorProfileDialogState extends ConsumerState<EditDoctorProfileDialog> {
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

    setState(() => _isSaving = false);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Doctor profile updated successfully!'),
            backgroundColor: AppColors.severityMild,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile. Please try again.'),
            backgroundColor: AppColors.severitySevere,
          ),
        );
      }
    }
  }

  Future<void> _pickAndUploadAvatar() async {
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
                  'Upload Profile Picture',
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
                  'Maximum allowed size is 5 MB. The photo will be compressed automatically.',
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
                subtitle: const Text('Select an image from gallery'),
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
        EasyLoading.showError('Image size exceeds 5MB limit. Please choose a smaller photo.');
        return;
      }

      EasyLoading.show(status: 'Uploading & compressing avatar...');

      final error = await ref.read(doctorNotifierProvider.notifier).uploadAvatar(file);

      if (error == null) {
        // Update local avatar state from session
        final updatedDoc = ref.read(doctorNotifierProvider).whenOrNull(
              authenticated: (doc, patients, search) => doc,
            );
        if (mounted) {
          setState(() {
            _avatarUrl = updatedDoc?.avatarUrl ?? _avatarUrl;
          });
        }
        EasyLoading.showSuccess('Profile photo updated!');
      } else {
        EasyLoading.showError(error);
      }
    } catch (e) {
      EasyLoading.showError('Failed to pick photo: $e');
    }
  }

  Widget _buildAvatarPreview() {
    final hasAvatar = _avatarUrl != null && _avatarUrl!.isNotEmpty;
    final doctorName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : widget.doctor.name;

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickAndUploadAvatar,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(42),
                    child: hasAvatar
                        ? Image.network(
                            AppConstants.resolveImageUrl(_avatarUrl!),
                            width: 84,
                            height: 84,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => CircleAvatar(
                              radius: 42,
                              backgroundColor: AppColors.primaryBlueLight,
                              child: Text(
                                doctorName.isNotEmpty ? doctorName[0].toUpperCase() : 'D',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                            loadingBuilder: (_, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                width: 84,
                                height: 84,
                                color: AppColors.primaryBlueLight,
                                child: const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : CircleAvatar(
                            radius: 42,
                            backgroundColor: AppColors.primaryBlueLight,
                            child: Text(
                              doctorName.isNotEmpty ? doctorName[0].toUpperCase() : 'D',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Icon(CupertinoIcons.camera_fill, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickAndUploadAvatar,
              child: const Text(
                'Change Photo (Max 5 MB)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 680),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(CupertinoIcons.pencil_ellipsis_rectangle,
                      color: AppColors.primaryBlue, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Edit Doctor Profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.xmark_circle_fill, color: AppColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildAvatarPreview(),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name *',
                          prefixIcon: const Icon(CupertinoIcons.person_fill, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                prefixIcon: const Icon(CupertinoIcons.phone_fill, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: const Icon(CupertinoIcons.mail, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _specializationController,
                              decoration: InputDecoration(
                                labelText: 'Specialization',
                                hintText: 'e.g. Dermatologist',
                                prefixIcon: const Icon(CupertinoIcons.star_circle, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _hospitalController,
                              decoration: InputDecoration(
                                labelText: 'Hospital / Clinic',
                                prefixIcon: const Icon(CupertinoIcons.building_2_fill, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _degreesController,
                              decoration: InputDecoration(
                                labelText: 'Degrees',
                                hintText: 'MBBS, FCPS, MD',
                                prefixIcon: const Icon(CupertinoIcons.book, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _regNumberController,
                              decoration: InputDecoration(
                                labelText: 'BMDC Reg No.',
                                prefixIcon: const Icon(CupertinoIcons.number_square, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                filled: true,
                                fillColor: AppColors.cardSubtle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _consultationHoursController,
                        decoration: InputDecoration(
                          labelText: 'Consultation Hours',
                          hintText: 'e.g. Sat-Wed: 5:00 PM - 9:00 PM',
                          prefixIcon: const Icon(CupertinoIcons.time, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: AppColors.cardSubtle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bioController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Clinical Bio & Chamber Note',
                          hintText: 'Brief intro or chamber address...',
                          alignLabelWithHint: true,
                          prefixIcon: const Icon(CupertinoIcons.doc_plaintext, size: 20),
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
            const Divider(height: 24),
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
                      : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

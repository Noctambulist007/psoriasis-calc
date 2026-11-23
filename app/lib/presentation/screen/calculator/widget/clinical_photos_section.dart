import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/domain/model/patient/clinical_photo.dart';
import 'package:app/presentation/screen/calculator/notifier/clinical_photos_notifier.dart';
import 'package:app/presentation/theme/color.dart';

class ClinicalPhotosSection extends ConsumerStatefulWidget {
  final bool initialExpanded;

  const ClinicalPhotosSection({
    super.key,
    this.initialExpanded = true,
  });

  @override
  ConsumerState<ClinicalPhotosSection> createState() => _ClinicalPhotosSectionState();
}

class _ClinicalPhotosSectionState extends ConsumerState<ClinicalPhotosSection> {
  final ImagePicker _picker = ImagePicker();
  String _selectedCategory = 'All';
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  Future<void> _pickImage(ImageSource source) async {
    HapticFeedback.lightImpact();

    // Default category to current category filter if not 'All', otherwise 'Plaque / Body'
    String targetCategory = _selectedCategory == 'All' ? 'Plaque / Body' : _selectedCategory;

    // Show quick category selector before opening camera/gallery
    final categoryChoice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      source == ImageSource.camera ? CupertinoIcons.camera_fill : CupertinoIcons.photo_fill,
                      color: AppColors.primaryBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      source == ImageSource.camera ? 'Take Photo For' : 'Upload Photos For',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...ClinicalPhoto.categories.map((cat) {
                final isSelected = cat == targetCategory;
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 13,
                    backgroundColor: isSelected ? AppColors.primaryBlue : AppColors.cardSubtle,
                    child: Icon(
                      _categoryIcon(cat),
                      size: 14,
                      color: isSelected ? Colors.white : AppColors.primaryBlue,
                    ),
                  ),
                  title: Text(
                    cat,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
                    ),
                  ),
                  trailing: isSelected ? const Icon(CupertinoIcons.checkmark, size: 16, color: AppColors.primaryBlue) : null,
                  onTap: () => Navigator.pop(ctx, cat),
                );
              }),
            ],
          ),
        );
      },
    );

    if (categoryChoice == null && mounted) return;
    targetCategory = categoryChoice ?? targetCategory;

    try {
      if (source == ImageSource.camera) {
        final XFile? file = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1600,
          maxHeight: 1600,
        );
        if (file != null) {
          ref.read(clinicalPhotosProvider.notifier).addPhoto(file.path, targetCategory);
        }
      } else {
        final List<XFile> files = await _picker.pickMultiImage(
          imageQuality: 85,
          maxWidth: 1600,
          maxHeight: 1600,
        );
        if (files.isNotEmpty) {
          ref.read(clinicalPhotosProvider.notifier).addMultiplePhotos(
                files.map((f) => f.path).toList(),
                targetCategory,
              );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load image: $e')),
        );
      }
    }
  }

  IconData _categoryIcon(String category) {
    if (category.contains('Scalp')) return Icons.face_3_rounded;
    if (category.contains('Nail')) return CupertinoIcons.hand_draw;
    if (category.contains('Palmoplantar')) return CupertinoIcons.hand_raised;
    if (category.contains('Face')) return CupertinoIcons.person_crop_circle;
    return CupertinoIcons.bandage;
  }

  void _showFullImageView(BuildContext context, ClinicalPhoto photo) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Image.file(
                    File(photo.path),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        photo.category,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(CupertinoIcons.trash, color: Colors.redAccent),
                      onPressed: () {
                        ref.read(clinicalPhotosProvider.notifier).removePhoto(photo.id);
                        Navigator.pop(ctx);
                      },
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.clear_thick_circled, color: Colors.white),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPhotos = ref.watch(clinicalPhotosProvider);
    final displayedPhotos = _selectedCategory == 'All'
        ? allPhotos
        : allPhotos.where((p) => p.category == _selectedCategory).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: allPhotos.isNotEmpty ? AppColors.primaryBlueBorder : const Color(0xFFE2E8F0),
            width: allPhotos.isNotEmpty ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: allPhotos.isNotEmpty ? AppColors.primaryBlueLight : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        CupertinoIcons.photo_on_rectangle,
                        size: 18,
                        color: allPhotos.isNotEmpty ? AppColors.primaryBlue : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Patient Clinical Lesion Photos',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            allPhotos.isEmpty
                                ? 'Capture or upload lesion photos by category'
                                : '${allPhotos.length} photo${allPhotos.length == 1 ? '' : 's'} recorded for baseline/visit',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: allPhotos.isNotEmpty ? AppColors.primaryBlue : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (allPhotos.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlueLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${allPhotos.length}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Icon(
                      _isExpanded ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),

            if (_isExpanded) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Action Buttons: Camera & Gallery
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(CupertinoIcons.camera_fill, size: 17),
                            label: const Text(
                              'Take Photo',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            onPressed: () => _pickImage(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryBlue,
                              side: const BorderSide(color: AppColors.primaryBlue),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(CupertinoIcons.photo_on_rectangle, size: 17),
                            label: const Text(
                              'Add Gallery',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            onPressed: () => _pickImage(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),

                    if (allPhotos.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      // Category Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            'All',
                            ...ClinicalPhoto.categories,
                          ].map((cat) {
                            final count = cat == 'All'
                                ? allPhotos.length
                                : allPhotos.where((p) => p.category == cat).length;
                            if (cat != 'All' && count == 0) return const SizedBox.shrink();

                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: Text(
                                  cat == 'All' ? 'All ($count)' : '$cat ($count)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (_) => setState(() => _selectedCategory = cat),
                                backgroundColor: const Color(0xFFF8FAFC),
                                selectedColor: AppColors.primaryBlueLight,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isSelected ? AppColors.primaryBlue : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                showCheckmark: false,
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Image Grid
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: displayedPhotos.map((photo) {
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () => _showFullImageView(context, photo),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey.shade100,
                                    child: Image.file(
                                      File(photo.path),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Center(
                                        child: Icon(CupertinoIcons.exclamationmark_triangle, color: Colors.amber),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Category overlay chip
                              Positioned(
                                bottom: 4,
                                left: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    photo.category,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              // Delete button
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    ref.read(clinicalPhotosProvider.notifier).removePhoto(photo.id);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.7),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.xmark,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
                        ),
                        child: Column(
                          children: [
                            Icon(CupertinoIcons.camera_viewfinder, size: 30, color: Colors.grey.shade400),
                            const SizedBox(height: 6),
                            const Text(
                              'No Clinical Photos Added Yet',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Tap "Take Photo" or "Add Gallery" to attach lesion records.',
                              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

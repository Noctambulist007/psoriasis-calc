import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/model/patient/clinical_photo.dart';

class ClinicalPhotosNotifier extends StateNotifier<List<ClinicalPhoto>> {
  ClinicalPhotosNotifier() : super([]);

  void addPhoto(String path, String category, [String? notes]) {
    final photo = ClinicalPhoto(
      id: '${DateTime.now().millisecondsSinceEpoch}-${state.length}',
      path: path,
      category: category,
      timestamp: DateTime.now(),
      notes: notes,
    );
    state = [...state, photo];
  }

  void addMultiplePhotos(List<String> paths, String category) {
    final now = DateTime.now();
    final newPhotos = paths.asMap().entries.map((entry) {
      return ClinicalPhoto(
        id: '${now.millisecondsSinceEpoch}-${entry.key}',
        path: entry.value,
        category: category,
        timestamp: now,
      );
    }).toList();
    state = [...state, ...newPhotos];
  }

  void removePhoto(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void updatePhotoCategory(String id, String newCategory) {
    state = state.map((p) {
      if (p.id == id) {
        return p.copyWith(category: newCategory);
      }
      return p;
    }).toList();
  }

  void clear() {
    state = [];
  }
}

final clinicalPhotosProvider =
    StateNotifierProvider<ClinicalPhotosNotifier, List<ClinicalPhoto>>((ref) {
  return ClinicalPhotosNotifier();
});

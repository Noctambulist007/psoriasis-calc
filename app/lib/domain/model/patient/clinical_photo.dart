class ClinicalPhoto {
  final String id;
  final String path;
  final String category;
  final DateTime timestamp;
  final String? notes;

  const ClinicalPhoto({
    required this.id,
    required this.path,
    required this.category,
    required this.timestamp,
    this.notes,
  });

  static const List<String> categories = [
    'Plaque / Body',
    'Scalp Psoriasis',
    'Nail Psoriasis',
    'Palmoplantar',
    'Face & Neck',
    'Other / General',
  ];

  ClinicalPhoto copyWith({
    String? id,
    String? path,
    String? category,
    DateTime? timestamp,
    String? notes,
  }) {
    return ClinicalPhoto(
      id: id ?? this.id,
      path: path ?? this.path,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }
}

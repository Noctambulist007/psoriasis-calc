enum NapsiType {
  matrix,
  bed,
}

enum NapsiSign {
  // Matrix signs (A-D)
  pitting(type: NapsiType.matrix, code: 'A', label: 'Pitting'),
  leukonychia(type: NapsiType.matrix, code: 'B', label: 'Leukonychia'),
  redSpots(type: NapsiType.matrix, code: 'C', label: 'Red spots in lunula'),
  crumbling(type: NapsiType.matrix, code: 'D', label: 'Nail plate crumbling'),

  // Bed signs (E-H)
  onycholysis(type: NapsiType.bed, code: 'E', label: 'Onycholysis'),
  oilDrop(type: NapsiType.bed, code: 'F', label: 'Oil drop (salmon patch)'),
  splinterHemorrhages(type: NapsiType.bed, code: 'G', label: 'Splinter hemorrhages'),
  hyperkeratosis(type: NapsiType.bed, code: 'H', label: 'Subungual hyperkeratosis');

  final NapsiType type;
  final String code;
  final String label;

  const NapsiSign({required this.type, required this.code, required this.label});

  static NapsiSign? fromString(String? value) {
    return NapsiSign.values.where((e) => e.name == value || e.code == value).firstOrNull;
  }
}

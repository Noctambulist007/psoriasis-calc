enum PasiRegion {
  head(weight: 0.1, nameKey: 'Head'),
  trunk(weight: 0.3, nameKey: 'Trunk'),
  arms(weight: 0.2, nameKey: 'Upper Extremities (Arms)'),
  legs(weight: 0.4, nameKey: 'Lower Extremities (Legs)');

  final double weight;
  final String nameKey;

  const PasiRegion({required this.weight, required this.nameKey});

  static PasiRegion? fromString(String? value) {
    return PasiRegion.values.where((e) => e.name == value?.toLowerCase()).firstOrNull;
  }
}

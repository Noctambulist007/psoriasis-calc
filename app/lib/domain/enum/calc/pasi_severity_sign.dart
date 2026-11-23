enum PasiSeveritySign {
  erythema(label: 'Erythema (Redness)'),
  induration(label: 'Induration (Thickness)'),
  desquamation(label: 'Desquamation (Scaling)'),
  area(label: 'Area Score');

  final String label;
  const PasiSeveritySign({required this.label});

  static PasiSeveritySign? fromString(String? value) {
    return PasiSeveritySign.values.where((e) => e.name == value?.toLowerCase()).firstOrNull;
  }
}

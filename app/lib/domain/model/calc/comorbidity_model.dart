class ComorbidityItem {
  final String id;
  final String key;
  final String name;
  final String category;
  final String? description;
  final String? diagnosticCriteria;
  final String? specialistReferral;
  final bool isSelected;

  const ComorbidityItem({
    required this.id,
    required this.key,
    required this.name,
    required this.category,
    this.description,
    this.diagnosticCriteria,
    this.specialistReferral,
    this.isSelected = false,
  });

  ComorbidityItem copyWith({bool? isSelected}) {
    return ComorbidityItem(
      id: id,
      key: key,
      name: name,
      category: category,
      description: description,
      diagnosticCriteria: diagnosticCriteria,
      specialistReferral: specialistReferral,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

class ComorbidityResult {
  final int totalCount;
  final List<String> flaggedRisks;
  final List<String> specialistReferrals;

  const ComorbidityResult({
    required this.totalCount,
    required this.flaggedRisks,
    required this.specialistReferrals,
  });
}

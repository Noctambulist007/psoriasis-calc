class PasiRegionScore {
  final int erythema; // 0 - 4
  final int induration; // 0 - 4
  final int desquamation; // 0 - 4
  final int areaScore; // 0 - 6

  const PasiRegionScore({
    this.erythema = 0,
    this.induration = 0,
    this.desquamation = 0,
    this.areaScore = 0,
  });

  int get sumSigns => erythema + induration + desquamation;
}

class PasiInput {
  final PasiRegionScore head;
  final PasiRegionScore trunk;
  final PasiRegionScore arms;
  final PasiRegionScore legs;

  const PasiInput({
    this.head = const PasiRegionScore(),
    this.trunk = const PasiRegionScore(),
    this.arms = const PasiRegionScore(),
    this.legs = const PasiRegionScore(),
  });
}

class PasiResult {
  final double score;
  final double headContribution;
  final double trunkContribution;
  final double armsContribution;
  final double legsContribution;
  final double pasi50;
  final double pasi75;
  final double pasi90;
  final String severityCategory;

  const PasiResult({
    required this.score,
    required this.headContribution,
    required this.trunkContribution,
    required this.armsContribution,
    required this.legsContribution,
    required this.pasi50,
    required this.pasi75,
    required this.pasi90,
    required this.severityCategory,
  });
}

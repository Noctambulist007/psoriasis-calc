class BsaInput {
  final double head; // palms 0-10
  final double trunk; // palms 0-30
  final double arms; // palms 0-20
  final double legs; // palms 0-40

  const BsaInput({
    this.head = 0,
    this.trunk = 0,
    this.arms = 0,
    this.legs = 0,
  });

  double get totalBsa => head + trunk + arms + legs;
}

class BsaResult {
  final double bsaHead;
  final double bsaTrunk;
  final double bsaArms;
  final double bsaLegs;
  final double bsaTotal;
  final String severity; // Mild (<10%) or Severe (>=10%)

  const BsaResult({
    required this.bsaHead,
    required this.bsaTrunk,
    required this.bsaArms,
    required this.bsaLegs,
    required this.bsaTotal,
    required this.severity,
  });
}

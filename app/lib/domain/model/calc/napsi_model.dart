class NailSigns {
  final int fingerIndex; // 0 to 9 (Left Hand 1-5, Right Hand 1-5)
  final String fingerName;
  final bool pitting; // A
  final bool leukonychia; // B
  final bool redSpots; // C
  final bool crumbling; // D
  final bool onycholysis; // E
  final bool oilDrop; // F
  final bool splinterHemorrhages; // G
  final bool hyperkeratosis; // H

  const NailSigns({
    required this.fingerIndex,
    required this.fingerName,
    this.pitting = false,
    this.leukonychia = false,
    this.redSpots = false,
    this.crumbling = false,
    this.onycholysis = false,
    this.oilDrop = false,
    this.splinterHemorrhages = false,
    this.hyperkeratosis = false,
  });

  int get matrixScore => (pitting ? 1 : 0) + (leukonychia ? 1 : 0) + (redSpots ? 1 : 0) + (crumbling ? 1 : 0);
  int get bedScore => (onycholysis ? 1 : 0) + (oilDrop ? 1 : 0) + (splinterHemorrhages ? 1 : 0) + (hyperkeratosis ? 1 : 0);
  int get totalFingerScore => matrixScore + bedScore;
}

class NapsiInput {
  final List<NailSigns> fingers;

  const NapsiInput({required this.fingers});

  factory NapsiInput.defaultTenFingers() {
    final names = [
      'Left Thumb', 'Left Index', 'Left Middle', 'Left Ring', 'Left Little',
      'Right Thumb', 'Right Index', 'Right Middle', 'Right Ring', 'Right Little',
    ];
    return NapsiInput(
      fingers: List.generate(
        10,
        (i) => NailSigns(fingerIndex: i, fingerName: names[i]),
      ),
    );
  }
}

class NapsiResult {
  final int totalScore; // 0 to 80
  final int matrixTotal;
  final int bedTotal;

  const NapsiResult({
    required this.totalScore,
    required this.matrixTotal,
    required this.bedTotal,
  });
}

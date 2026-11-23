class AssessmentRecord {
  final String id;
  final String patientId;
  final String userId;
  final String? patientName;
  final String visitType;
  final DateTime? visitDate;
  final double bsaTotal;
  final double pasiScore;
  final bool pasi50;
  final bool pasi75;
  final bool pasi90;
  final String? pgaScore;
  final String? dermoscopicVascular;
  final String? dermoscopicScale;
  final String? dermoscopicBackground;
  final String? dermoscopicAdditional;
  final String? adverseEffects;
  final int? dlqiScore;
  final int napsiTotal;
  final List<String> flaggedComorbidities;
  final String? notes;
  final DateTime createdAt;

  const AssessmentRecord({
    required this.id,
    required this.patientId,
    required this.userId,
    this.patientName,
    this.visitType = 'BASELINE',
    this.visitDate,
    required this.bsaTotal,
    required this.pasiScore,
    required this.pasi50,
    required this.pasi75,
    required this.pasi90,
    this.pgaScore,
    this.dermoscopicVascular,
    this.dermoscopicScale,
    this.dermoscopicBackground,
    this.dermoscopicAdditional,
    this.adverseEffects,
    this.dlqiScore,
    required this.napsiTotal,
    required this.flaggedComorbidities,
    this.notes,
    required this.createdAt,
  });
}

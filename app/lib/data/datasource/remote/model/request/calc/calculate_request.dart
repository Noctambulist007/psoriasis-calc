class CalculateRequest {
  final String? patientId;
  final String? patientName;
  final String? patientMobile;
  final String? patientGender;
  final String? patientCategory;
  final String? patientSubcategory;
  final String? firstTreatment;
  final String? secondTreatment;
  final String? visitType;
  final List<String>? previousTreatments;
  final Map<String, dynamic>? bsa;
  final Map<String, dynamic>? pasi;
  final Map<String, dynamic>? napsi;
  final Map<String, dynamic>? comorbidities;
  final String? pgaScore;
  final String? dermoscopicVascular;
  final String? dermoscopicScale;
  final String? dermoscopicBackground;
  final String? dermoscopicAdditional;
  final String? adverseEffects;
  final int? dlqiScore;
  final bool generatePdf;
  final bool saveToDb;

  const CalculateRequest({
    this.patientId,
    this.patientName,
    this.patientMobile,
    this.patientGender,
    this.patientCategory,
    this.patientSubcategory,
    this.firstTreatment,
    this.secondTreatment,
    this.visitType,
    this.previousTreatments,
    this.pgaScore,
    this.dermoscopicVascular,
    this.dermoscopicScale,
    this.dermoscopicBackground,
    this.dermoscopicAdditional,
    this.adverseEffects,
    this.dlqiScore,
    this.bsa,
    this.pasi,
    this.napsi,
    this.comorbidities,
    this.generatePdf = true,
    this.saveToDb = false,
  });

  Map<String, dynamic> toJson() => {
        if (patientId != null) 'patientId': patientId,
        if (visitType != null) 'visitType': visitType,
        if (patientCategory != null) 'patientCategory': patientCategory,
        if (patientSubcategory != null) 'patientSubcategory': patientSubcategory,
        if (firstTreatment != null) 'firstTreatment': firstTreatment,
        if (secondTreatment != null) 'secondTreatment': secondTreatment,
        if (pgaScore != null) 'pgaScore': pgaScore,
        if (dermoscopicVascular != null) 'dermoscopicVascular': dermoscopicVascular,
        if (dermoscopicScale != null) 'dermoscopicScale': dermoscopicScale,
        if (dermoscopicBackground != null) 'dermoscopicBackground': dermoscopicBackground,
        if (dermoscopicAdditional != null) 'dermoscopicAdditional': dermoscopicAdditional,
        if (adverseEffects != null) 'adverseEffects': adverseEffects,
        if (dlqiScore != null) 'dlqiScore': dlqiScore,
        'patientName': patientName,
        'patientMobile': patientMobile,
        'patientGender': patientGender,
        'previousTreatments': previousTreatments,
        'bsa': bsa,
        'pasi': pasi,
        'napsi': napsi,
        'comorbidities': comorbidities,
        'generatePdf': generatePdf,
        'saveToDb': saveToDb,
      };
}

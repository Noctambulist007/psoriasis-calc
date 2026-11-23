import 'package:app/data/datasource/remote/model/response/calc/calculate_response.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';

extension CalculateResponseMapper on CalculateResponse {
  AssessmentCalculationResult toAssessmentCalculationResult({
    String? name,
    String? mobile,
    String? gender,
    List<String>? previousTreatments,
  }) {
    final bsaData = bsa ?? {};
    final pasiData = pasi ?? {};
    final napsiData = napsi ?? {};
    final comorData = comorbidityRisks ?? {};

    final calcBsaHead = (bsaData['bsaHead'] as num?)?.toDouble() ?? bsaHead ?? 0.0;
    final calcBsaTrunk = (bsaData['bsaTrunk'] as num?)?.toDouble() ?? bsaTrunk ?? 0.0;
    final calcBsaArms = (bsaData['bsaArms'] as num?)?.toDouble() ?? bsaArms ?? 0.0;
    final calcBsaLegs = (bsaData['bsaLegs'] as num?)?.toDouble() ?? bsaLegs ?? 0.0;
    final calcBsaTotal = (bsaData['bsaTotal'] as num?)?.toDouble() ?? bsaTotal ?? 0.0;

    final calcPasiScore = (pasiData['pasiScore'] as num?)?.toDouble() ?? pasiScore ?? 0.0;
    final subscores = (pasiData['subscores'] as Map<String, dynamic>?) ?? {};
    final headSub = (subscores['head'] as num?)?.toDouble() ?? pasiHead ?? 0.0;
    final trunkSub = (subscores['trunk'] as num?)?.toDouble() ?? pasiTrunk ?? 0.0;
    final armsSub = (subscores['arms'] as num?)?.toDouble() ?? pasiArms ?? 0.0;
    final legsSub = (subscores['legs'] as num?)?.toDouble() ?? pasiLegs ?? 0.0;

    final calcNapsiTotal = (napsiData['napsiTotal'] as num?)?.toInt() ?? napsiTotal ?? 0;

    final rawFlagged = (comorData['flaggedSummary'] as List?)?.map((e) => e.toString()).toList() ??
        flaggedComorbidities ??
        [];

    return AssessmentCalculationResult(
      bsa: BsaResult(
        bsaHead: calcBsaHead,
        bsaTrunk: calcBsaTrunk,
        bsaArms: calcBsaArms,
        bsaLegs: calcBsaLegs,
        bsaTotal: calcBsaTotal,
        severity: (bsaData['isSevere'] == true || calcBsaTotal > 10) ? 'Severe' : 'Mild-Moderate',
      ),
      pasi: PasiResult(
        score: calcPasiScore,
        headContribution: headSub,
        trunkContribution: trunkSub,
        armsContribution: armsSub,
        legsContribution: legsSub,
        pasi50: (pasiData['pasi50Target'] as num?)?.toDouble() ?? pasi50 ?? 0.0,
        pasi75: (pasiData['pasi75Target'] as num?)?.toDouble() ?? pasi75 ?? 0.0,
        pasi90: (pasiData['pasi90Target'] as num?)?.toDouble() ?? pasi90 ?? 0.0,
        severityCategory: calcPasiScore >= 10 ? 'Severe' : (calcPasiScore >= 5 ? 'Moderate' : 'Mild'),
      ),
      napsi: NapsiResult(
        totalScore: calcNapsiTotal,
        matrixTotal: napsiMatrix ?? 0,
        bedTotal: napsiBed ?? 0,
      ),
      comorbidity: ComorbidityResult(
        totalCount: rawFlagged.length,
        flaggedRisks: rawFlagged,
        specialistReferrals: specialistReferrals ?? [],
      ),
      patientName: name,
      patientMobile: mobile,
      patientGender: gender,
      previousTreatments: previousTreatments,
      pdfBase64: pdfBase64,
      pdfUrl: pdfUrl,
      assessmentId: assessmentId,
      patientId: patientId,
      reportId: reportId,
      calculatedAt: DateTime.now(),
    );
  }
}

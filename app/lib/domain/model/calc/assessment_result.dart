import 'bsa_model.dart';
import 'pasi_model.dart';
import 'napsi_model.dart';
import 'comorbidity_model.dart';

class AssessmentCalculationResult {
  final BsaResult bsa;
  final PasiResult pasi;
  final NapsiResult napsi;
  final ComorbidityResult comorbidity;
  final String? patientName;
  final String? patientMobile;
  final String? patientGender;
  final List<String>? previousTreatments;
  final String? pdfBase64;
  final String? pdfUrl;
  final String? assessmentId;
  final String? patientId;
  final String? reportId;
  final DateTime calculatedAt;

  const AssessmentCalculationResult({
    required this.bsa,
    required this.pasi,
    required this.napsi,
    required this.comorbidity,
    this.patientName,
    this.patientMobile,
    this.patientGender,
    this.previousTreatments,
    this.pdfBase64,
    this.pdfUrl,
    this.assessmentId,
    this.patientId,
    this.reportId,
    required this.calculatedAt,
  });
}

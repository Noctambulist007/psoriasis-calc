import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/assessment_result.dart';

abstract class CalcRepository {
  Future<AssessmentCalculationResult> calculate({
    required BsaInput bsaInput,
    required PasiInput pasiInput,
    required NapsiInput napsiInput,
    required List<ComorbidityItem> comorbiditiesInput,
    String? patientId,
    String? patientName,
    String? patientMobile,
    String? patientGender,
    String? patientCategory,
    String? patientSubcategory,
    String? firstTreatment,
    String? secondTreatment,
    String? visitType,
    List<String>? previousTreatments,
    bool saveToDb = false,
  });
}

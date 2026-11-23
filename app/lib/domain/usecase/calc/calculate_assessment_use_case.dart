import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/domain/repository/calc_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class CalculateAssessmentUseCase {
  final CalcRepository calcRepository;

  CalculateAssessmentUseCase({required this.calcRepository});

  Future<Result<AssessmentCalculationResult>> call({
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
  }) async {
    return await calcRepository
        .calculate(
          bsaInput: bsaInput,
          pasiInput: pasiInput,
          napsiInput: napsiInput,
          comorbiditiesInput: comorbiditiesInput,
          patientId: patientId,
          patientName: patientName,
          patientMobile: patientMobile,
          patientGender: patientGender,
          patientCategory: patientCategory,
          patientSubcategory: patientSubcategory,
          firstTreatment: firstTreatment,
          secondTreatment: secondTreatment,
          visitType: visitType,
          previousTreatments: previousTreatments,
          saveToDb: saveToDb,
        )
        .then((res) => Result.success(res))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

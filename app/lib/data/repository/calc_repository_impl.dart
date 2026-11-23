import 'package:app/data/datasource/remote/model/request/calc/calculate_request.dart';
import 'package:app/data/repository/source/remote/calc_remote_data_source.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/repository/calc_repository.dart';

class CalcRepositoryImpl implements CalcRepository {
  final CalcRemoteDataSource calcRemoteDataSource;

  CalcRepositoryImpl({required this.calcRemoteDataSource});

  @override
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
  }) async {
    final selectedComorbidityKeys = comorbiditiesInput
        .where((e) => e.isSelected)
        .map((e) => e.key)
        .toSet();

    final request = CalculateRequest(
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
      bsa: {
        'head': bsaInput.head / 10.0,
        'trunk': bsaInput.trunk / 30.0,
        'arms': bsaInput.arms / 20.0,
        'legs': bsaInput.legs / 40.0,
      },
      pasi: {
        'head': {
          'erythema': pasiInput.head.erythema,
          'induration': pasiInput.head.induration,
          'desquamation': pasiInput.head.desquamation,
          'areaScore': pasiInput.head.areaScore,
        },
        'trunk': {
          'erythema': pasiInput.trunk.erythema,
          'induration': pasiInput.trunk.induration,
          'desquamation': pasiInput.trunk.desquamation,
          'areaScore': pasiInput.trunk.areaScore,
        },
        'arms': {
          'erythema': pasiInput.arms.erythema,
          'induration': pasiInput.arms.induration,
          'desquamation': pasiInput.arms.desquamation,
          'areaScore': pasiInput.arms.areaScore,
        },
        'legs': {
          'erythema': pasiInput.legs.erythema,
          'induration': pasiInput.legs.induration,
          'desquamation': pasiInput.legs.desquamation,
          'areaScore': pasiInput.legs.areaScore,
        },
      },
      napsi: {
        'nails': napsiInput.fingers.map((f) {
          final matrixScore = (f.pitting ? 1 : 0) +
              (f.leukonychia ? 1 : 0) +
              (f.redSpots ? 1 : 0) +
              (f.crumbling ? 1 : 0);
          final bedScore = (f.onycholysis ? 1 : 0) +
              (f.oilDrop ? 1 : 0) +
              (f.hyperkeratosis ? 1 : 0) +
              (f.splinterHemorrhages ? 1 : 0);
          return {
            'fingerIndex': f.fingerIndex,
            'totalScore': matrixScore + bedScore,
            'matrix': {
              'A': f.pitting,
              'B': f.leukonychia,
              'C': f.crumbling,
              'D': f.redSpots,
            },
            'bed': {
              'E': f.onycholysis,
              'F': f.oilDrop,
              'G': f.hyperkeratosis,
              'H': f.splinterHemorrhages,
            },
          };
        }).toList(),
      },
      comorbidities: {
        'sex': patientGender ?? 'Female',
        'psaPeripheralPain': selectedComorbidityKeys.contains('PSA_TREATED'),
        'alcoholCage': selectedComorbidityKeys.any((k) => k.contains('ALCOHOL')),
        'smokerType': selectedComorbidityKeys.any((k) => k.contains('SMOKER')) ? 'Smoker' : 'Non-smoking',
        'hadsAnxietyHigh': selectedComorbidityKeys.any((k) => k.contains('ANXIETY')),
        'hadsDepressionSelect': selectedComorbidityKeys.any((k) => k.contains('DEPRESSION')) ? '8' : '0',
        'cancerSuspicion': selectedComorbidityKeys.any((k) => k.contains('CANCER')),
        'liverEnzymesChanged': selectedComorbidityKeys.any((k) => k.contains('LIVER')),
        'ibdChronicDiarrhea': selectedComorbidityKeys.any((k) => k.contains('IBD')),
      },
      generatePdf: true,
      saveToDb: saveToDb,
    );

    return await calcRemoteDataSource.calculate(request);
  }
}

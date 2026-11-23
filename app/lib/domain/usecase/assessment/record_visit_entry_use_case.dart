import 'package:app/domain/model/assessment/assessment_record.dart';
import 'package:app/domain/repository/assessment_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class RecordVisitEntryUseCase {
  final AssessmentRepository _assessmentRepository;

  RecordVisitEntryUseCase({required AssessmentRepository assessmentRepository})
      : _assessmentRepository = assessmentRepository;

  Future<Result<AssessmentRecord>> call({
    required String patientId,
    required String visitType,
    DateTime? visitDate,
    double? customPasiScore,
    String? pgaScore,
    String? dermoscopicVascular,
    String? dermoscopicScale,
    String? dermoscopicBackground,
    String? dermoscopicAdditional,
    String? adverseEffects,
    int? dlqiScore,
    String? notes,
  }) async {
    return await _assessmentRepository
        .createVisitEntry(
          patientId: patientId,
          visitType: visitType,
          visitDate: visitDate,
          customPasiScore: customPasiScore,
          pgaScore: pgaScore,
          dermoscopicVascular: dermoscopicVascular,
          dermoscopicScale: dermoscopicScale,
          dermoscopicBackground: dermoscopicBackground,
          dermoscopicAdditional: dermoscopicAdditional,
          adverseEffects: adverseEffects,
          dlqiScore: dlqiScore,
          notes: notes,
        )
        .then((record) => Result.success(record))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

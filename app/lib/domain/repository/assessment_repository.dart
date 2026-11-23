import 'package:app/domain/model/assessment/assessment_record.dart';

abstract class AssessmentRepository {
  Future<List<AssessmentRecord>> getAssessments({String? patientId});
  Future<AssessmentRecord> getAssessmentById({required String id});
  Future<AssessmentRecord> createVisitEntry({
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
  });
}

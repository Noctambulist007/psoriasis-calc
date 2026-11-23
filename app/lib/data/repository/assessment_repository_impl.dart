import 'package:app/data/datasource/remote/model/request/assessment/create_assessment_entry_request.dart';
import 'package:app/data/repository/source/remote/assessment_remote_data_source.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';
import 'package:app/domain/repository/assessment_repository.dart';

class AssessmentRepositoryImpl implements AssessmentRepository {
  final AssessmentRemoteDataSource assessmentRemoteDataSource;

  AssessmentRepositoryImpl({required this.assessmentRemoteDataSource});

  @override
  Future<List<AssessmentRecord>> getAssessments({String? patientId}) =>
      assessmentRemoteDataSource.getAssessments(patientId: patientId);

  @override
  Future<AssessmentRecord> getAssessmentById({required String id}) =>
      assessmentRemoteDataSource.getAssessmentById(id: id);

  @override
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
  }) {
    final request = CreateAssessmentEntryRequest(
      patientId: patientId,
      visitType: visitType,
      visitDate: visitDate?.toIso8601String(),
      customPasiScore: customPasiScore,
      pgaScore: pgaScore,
      dermoscopicVascular: dermoscopicVascular,
      dermoscopicScale: dermoscopicScale,
      dermoscopicBackground: dermoscopicBackground,
      dermoscopicAdditional: dermoscopicAdditional,
      adverseEffects: adverseEffects,
      dlqiScore: dlqiScore,
      notes: notes,
    );
    return assessmentRemoteDataSource.createVisitEntry(request);
  }
}

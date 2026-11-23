import 'package:app/data/datasource/remote/api/assessment_api.dart';
import 'package:app/data/datasource/remote/model/request/assessment/create_assessment_entry_request.dart';
import 'package:app/data/repository/source/remote/assessment_remote_data_source.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';

class AssessmentRemoteDataSourceImpl extends AssessmentRemoteDataSource {
  final AssessmentApi _assessmentApi;

  AssessmentRemoteDataSourceImpl({required AssessmentApi assessmentApi})
      : _assessmentApi = assessmentApi;

  @override
  Future<List<AssessmentRecord>> getAssessments({String? patientId}) =>
      _assessmentApi.getAssessments(patientId: patientId);

  @override
  Future<AssessmentRecord> getAssessmentById({required String id}) =>
      _assessmentApi.getAssessmentById(id: id);

  @override
  Future<AssessmentRecord> createVisitEntry(CreateAssessmentEntryRequest request) =>
      _assessmentApi.createVisitEntry(request);
}

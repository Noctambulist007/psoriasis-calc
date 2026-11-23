import 'package:app/data/datasource/remote/model/request/assessment/create_assessment_entry_request.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';

abstract class AssessmentRemoteDataSource {
  Future<List<AssessmentRecord>> getAssessments({String? patientId});
  Future<AssessmentRecord> getAssessmentById({required String id});
  Future<AssessmentRecord> createVisitEntry(CreateAssessmentEntryRequest request);
}

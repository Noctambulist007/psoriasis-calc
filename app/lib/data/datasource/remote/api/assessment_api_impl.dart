import 'package:app/data/datasource/remote/api/assessment_api.dart';
import 'package:app/data/datasource/remote/model/request/assessment/create_assessment_entry_request.dart';
import 'package:app/data/datasource/remote/model/response/assessment/assessment_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/assessment/assessment_mapper.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';

class AssessmentApiImpl extends AssessmentApi {
  final ApiClient _client;
  static const String assessmentsUrl = '/assessments';

  AssessmentApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<AssessmentRecord>> getAssessments({String? patientId}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (patientId != null) queryParams['patientId'] = patientId;

      final response = await _client.get<List<dynamic>, List<AssessmentRecord>>(
        path: assessmentsUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => AssessmentResponse.fromJson(e as Map<String, dynamic>).toAssessmentRecord())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AssessmentRecord> getAssessmentById({required String id}) async {
    try {
      final response = await _client.get<JSONObject, AssessmentRecord>(
        path: '$assessmentsUrl/$id',
        converter: (json) => AssessmentResponse.fromJson(json).toAssessmentRecord(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AssessmentRecord> createVisitEntry(CreateAssessmentEntryRequest request) async {
    try {
      final response = await _client.post<JSONObject, AssessmentRecord>(
        path: assessmentsUrl,
        data: request.toJson(),
        converter: (json) => AssessmentResponse.fromJson(json).toAssessmentRecord(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

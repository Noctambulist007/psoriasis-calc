import 'package:app/data/datasource/remote/api/calc_api.dart';
import 'package:app/data/datasource/remote/model/request/calc/calculate_request.dart';
import 'package:app/data/datasource/remote/model/response/calc/calculate_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/calc/calculate_mapper.dart';
import 'package:app/domain/model/calc/assessment_result.dart';

class CalcApiImpl extends CalcApi {
  final ApiClient _client;
  static const String calculateUrl = '/calculate';

  CalcApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<AssessmentCalculationResult> calculate(CalculateRequest request) async {
    try {
      final response = await _client.post<JSONObject, AssessmentCalculationResult>(
        path: calculateUrl,
        data: request.toJson(),
        converter: (json) => CalculateResponse.fromJson(json).toAssessmentCalculationResult(
          name: request.patientName,
          mobile: request.patientMobile,
          gender: request.patientGender,
          previousTreatments: request.previousTreatments,
        ),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

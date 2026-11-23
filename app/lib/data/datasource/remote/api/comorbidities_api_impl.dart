import 'package:app/data/datasource/remote/api/comorbidities_api.dart';
import 'package:app/data/datasource/remote/model/response/comorbidities/comorbidity_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/comorbidities/comorbidity_mapper.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';

class ComorbiditiesApiImpl extends ComorbiditiesApi {
  final ApiClient _client;
  static const String comorbiditiesUrl = '/comorbidities';

  ComorbiditiesApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<ComorbidityItem>> getComorbidities({String? category}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;

      final response = await _client.get<List<dynamic>, List<ComorbidityItem>>(
        path: comorbiditiesUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => ComorbidityResponse.fromJson(e as Map<String, dynamic>).toComorbidityItem())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

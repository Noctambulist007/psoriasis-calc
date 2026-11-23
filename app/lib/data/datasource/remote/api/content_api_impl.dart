import 'package:app/data/datasource/remote/api/content_api.dart';
import 'package:app/data/datasource/remote/model/response/content/content_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/content/content_mapper.dart';
import 'package:app/domain/model/content/medical_guide.dart';

class ContentApiImpl extends ContentApi {
  final ApiClient _client;
  static const String contentUrl = '/content';

  ContentApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<MedicalGuide>> getAllGuides({bool publishedOnly = true}) async {
    try {
      final response = await _client.get<List<dynamic>, List<MedicalGuide>>(
        path: contentUrl,
        queryParameters: {'publishedOnly': publishedOnly},
        converter: (jsonList) => jsonList
            .map((e) => ContentResponse.fromJson(e as Map<String, dynamic>).toMedicalGuide())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<MedicalGuide> getGuideBySlug({required String slug}) async {
    try {
      final response = await _client.get<JSONObject, MedicalGuide>(
        path: '$contentUrl/$slug',
        converter: (json) => ContentResponse.fromJson(json).toMedicalGuide(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

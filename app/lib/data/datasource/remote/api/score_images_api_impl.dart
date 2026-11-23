import 'package:app/data/datasource/remote/api/score_images_api.dart';
import 'package:app/data/datasource/remote/model/response/score_images/score_image_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/score_images/score_image_mapper.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';

class ScoreImagesApiImpl extends ScoreImagesApi {
  final ApiClient _client;
  static const String scoreImagesUrl = '/score-images';

  ScoreImagesApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<ScoreImageItem>> getAllScoreImages({String? category}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;

      final response = await _client.get<List<dynamic>, List<ScoreImageItem>>(
        path: scoreImagesUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => ScoreImageResponse.fromJson(e as Map<String, dynamic>).toScoreImageItem())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ScoreImageItem> getScoreImageById({required String id}) async {
    try {
      final response = await _client.get<JSONObject, ScoreImageItem>(
        path: '$scoreImagesUrl/$id',
        converter: (json) => ScoreImageResponse.fromJson(json).toScoreImageItem(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

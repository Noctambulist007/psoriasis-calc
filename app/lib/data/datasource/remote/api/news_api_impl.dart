import 'package:app/data/datasource/remote/api/news_api.dart';
import 'package:app/data/datasource/remote/model/response/news/breaking_news_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/domain/model/news/breaking_news.dart';

class NewsApiImpl extends NewsApi {
  final ApiClient _client;
  static const String newsUrl = '/breaking-news';

  NewsApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<BreakingNews>> getBreakingNews({bool activeOnly = true}) async {
    try {
      final queryParams = <String, dynamic>{'activeOnly': activeOnly};
      final response = await _client.get<List<dynamic>, List<BreakingNews>>(
        path: newsUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => BreakingNewsResponse.fromJson(e as Map<String, dynamic>).toBreakingNews())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

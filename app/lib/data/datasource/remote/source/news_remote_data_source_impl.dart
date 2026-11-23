import 'package:app/data/datasource/remote/api/news_api.dart';
import 'package:app/data/datasource/remote/source/news_remote_data_source.dart';
import 'package:app/domain/model/news/breaking_news.dart';

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  final NewsApi _newsApi;

  NewsRemoteDataSourceImpl({required NewsApi newsApi}) : _newsApi = newsApi;

  @override
  Future<List<BreakingNews>> getBreakingNews({bool activeOnly = true}) {
    return _newsApi.getBreakingNews(activeOnly: activeOnly);
  }
}

import 'package:app/domain/model/news/breaking_news.dart';

abstract class NewsRemoteDataSource {
  Future<List<BreakingNews>> getBreakingNews({bool activeOnly = true});
}

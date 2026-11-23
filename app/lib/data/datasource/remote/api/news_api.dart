import 'package:app/domain/model/news/breaking_news.dart';

abstract class NewsApi {
  Future<List<BreakingNews>> getBreakingNews({bool activeOnly = true});
}

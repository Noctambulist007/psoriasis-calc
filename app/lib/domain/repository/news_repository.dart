import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/util/result.dart';

abstract class NewsRepository {
  Future<Result<List<BreakingNews>>> getBreakingNews({bool activeOnly = true});
}

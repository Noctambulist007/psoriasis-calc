import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/repository/news_repository.dart';
import 'package:app/domain/util/result.dart';

class GetBreakingNewsUseCase {
  final NewsRepository _newsRepository;

  GetBreakingNewsUseCase({required NewsRepository newsRepository})
      : _newsRepository = newsRepository;

  Future<Result<List<BreakingNews>>> execute({bool activeOnly = true}) {
    return _newsRepository.getBreakingNews(activeOnly: activeOnly);
  }
}

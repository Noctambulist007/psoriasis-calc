import 'package:app/data/datasource/remote/source/news_remote_data_source.dart';
import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/repository/news_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource _remoteDataSource;

  NewsRepositoryImpl({required NewsRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<List<BreakingNews>>> getBreakingNews({bool activeOnly = true}) async {
    try {
      final newsList = await _remoteDataSource.getBreakingNews(activeOnly: activeOnly);
      return Result.success(newsList);
    } catch (e) {
      if (e is Exception) {
        return Result.failure(Failure.mapDioException(e));
      }
      return Result.failure(Failure.unknownException(message: e.toString()));
    }
  }
}

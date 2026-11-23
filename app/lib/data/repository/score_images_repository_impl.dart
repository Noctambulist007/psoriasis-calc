import 'package:app/data/repository/source/remote/score_images_remote_data_source.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/domain/repository/score_images_repository.dart';

class ScoreImagesRepositoryImpl implements ScoreImagesRepository {
  final ScoreImagesRemoteDataSource scoreImagesRemoteDataSource;

  ScoreImagesRepositoryImpl({required this.scoreImagesRemoteDataSource});

  @override
  Future<List<ScoreImageItem>> getAllScoreImages({String? category}) =>
      scoreImagesRemoteDataSource.getAllScoreImages(category: category);

  @override
  Future<ScoreImageItem> getScoreImageById({required String id}) =>
      scoreImagesRemoteDataSource.getScoreImageById(id: id);
}

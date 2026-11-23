import 'package:app/data/datasource/remote/api/score_images_api.dart';
import 'package:app/data/repository/source/remote/score_images_remote_data_source.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';

class ScoreImagesRemoteDataSourceImpl extends ScoreImagesRemoteDataSource {
  final ScoreImagesApi _scoreImagesApi;

  ScoreImagesRemoteDataSourceImpl({required ScoreImagesApi scoreImagesApi})
      : _scoreImagesApi = scoreImagesApi;

  @override
  Future<List<ScoreImageItem>> getAllScoreImages({String? category}) =>
      _scoreImagesApi.getAllScoreImages(category: category);

  @override
  Future<ScoreImageItem> getScoreImageById({required String id}) =>
      _scoreImagesApi.getScoreImageById(id: id);
}

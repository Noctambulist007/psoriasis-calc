import 'package:app/domain/model/score_image/score_image_item.dart';

abstract class ScoreImagesRemoteDataSource {
  Future<List<ScoreImageItem>> getAllScoreImages({String? category});
  Future<ScoreImageItem> getScoreImageById({required String id});
}

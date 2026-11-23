import 'package:app/data/datasource/remote/model/response/score_images/score_image_response.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';

extension ScoreImageResponseMapper on ScoreImageResponse {
  ScoreImageItem toScoreImageItem() {
    return ScoreImageItem(
      id: id,
      title: title,
      category: category,
      grade: score > 0 ? score : (grade ?? 0),
      imageUrl: imageUrl,
      description: description,
    );
  }
}

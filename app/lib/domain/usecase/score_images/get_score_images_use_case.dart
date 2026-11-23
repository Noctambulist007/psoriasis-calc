import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/domain/repository/score_images_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetScoreImagesUseCase {
  final ScoreImagesRepository _scoreImagesRepository;

  GetScoreImagesUseCase({required ScoreImagesRepository scoreImagesRepository})
      : _scoreImagesRepository = scoreImagesRepository;

  Future<Result<List<ScoreImageItem>>> call({String? category}) async {
    try {
      final items = await _scoreImagesRepository.getAllScoreImages(category: category);
      return Result.success(items);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(Failure.unknownException(message: e.toString()));
    }
  }
}

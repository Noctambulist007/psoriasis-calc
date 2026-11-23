import 'package:app/domain/model/content/medical_guide.dart';
import 'package:app/domain/repository/content_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetMedicalGuidesUseCase {
  final ContentRepository _contentRepository;

  GetMedicalGuidesUseCase({required ContentRepository contentRepository})
      : _contentRepository = contentRepository;

  Future<Result<List<MedicalGuide>>> call({bool publishedOnly = true}) async {
    return await _contentRepository
        .getAllGuides(publishedOnly: publishedOnly)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

import 'package:app/domain/model/content/medical_guide.dart';
import 'package:app/domain/repository/content_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetGuideBySlugUseCase {
  final ContentRepository _contentRepository;

  GetGuideBySlugUseCase({required ContentRepository contentRepository})
      : _contentRepository = contentRepository;

  Future<Result<MedicalGuide>> call({required String slug}) async {
    return await _contentRepository
        .getGuideBySlug(slug: slug)
        .then((guide) => Result.success(guide))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

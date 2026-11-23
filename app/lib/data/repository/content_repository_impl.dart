import 'package:app/data/repository/source/remote/content_remote_data_source.dart';
import 'package:app/domain/model/content/medical_guide.dart';
import 'package:app/domain/repository/content_repository.dart';

class ContentRepositoryImpl implements ContentRepository {
  final ContentRemoteDataSource contentRemoteDataSource;

  ContentRepositoryImpl({required this.contentRemoteDataSource});

  @override
  Future<List<MedicalGuide>> getAllGuides({bool publishedOnly = true}) =>
      contentRemoteDataSource.getAllGuides(publishedOnly: publishedOnly);

  @override
  Future<MedicalGuide> getGuideBySlug({required String slug}) =>
      contentRemoteDataSource.getGuideBySlug(slug: slug);
}

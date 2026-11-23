import 'package:app/data/datasource/remote/api/content_api.dart';
import 'package:app/data/repository/source/remote/content_remote_data_source.dart';
import 'package:app/domain/model/content/medical_guide.dart';

class ContentRemoteDataSourceImpl extends ContentRemoteDataSource {
  final ContentApi _contentApi;

  ContentRemoteDataSourceImpl({required ContentApi contentApi}) : _contentApi = contentApi;

  @override
  Future<List<MedicalGuide>> getAllGuides({bool publishedOnly = true}) =>
      _contentApi.getAllGuides(publishedOnly: publishedOnly);

  @override
  Future<MedicalGuide> getGuideBySlug({required String slug}) =>
      _contentApi.getGuideBySlug(slug: slug);
}

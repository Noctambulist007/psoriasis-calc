import 'package:app/domain/model/content/medical_guide.dart';

abstract class ContentRemoteDataSource {
  Future<List<MedicalGuide>> getAllGuides({bool publishedOnly = true});
  Future<MedicalGuide> getGuideBySlug({required String slug});
}

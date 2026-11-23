import 'package:app/data/datasource/remote/model/response/content/content_response.dart';
import 'package:app/domain/model/content/medical_guide.dart';

extension ContentResponseMapper on ContentResponse {
  MedicalGuide toMedicalGuide() {
    final finalContent = htmlContent ?? contentHtml ?? '';
    final finalSummary = summary ?? (title.isNotEmpty ? title : 'Medical Protocol Guide');
    return MedicalGuide(
      id: id,
      title: title,
      slug: slug,
      summary: finalSummary,
      contentHtml: finalContent,
      category: category,
      coverImageUrl: coverImageUrl,
      readingTimeMinutes: readingTimeMinutes,
      isPublished: isPublished,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
      updatedAt: updatedAt != null ? DateTime.tryParse(updatedAt!) ?? DateTime.now() : DateTime.now(),
    );
  }
}

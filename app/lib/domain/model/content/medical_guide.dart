class MedicalGuide {
  final String id;
  final String title;
  final String slug;
  final String summary;
  final String contentHtml;
  final String? category;
  final String? coverImageUrl;
  final int readingTimeMinutes;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicalGuide({
    required this.id,
    required this.title,
    required this.slug,
    required this.summary,
    required this.contentHtml,
    this.category,
    this.coverImageUrl,
    required this.readingTimeMinutes,
    required this.isPublished,
    required this.createdAt,
    required this.updatedAt,
  });
}

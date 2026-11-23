class ScoreImageItem {
  final String id;
  final String title;
  final String category; // Erythema, Thickness, Scaling, Area, NAPSI
  final int grade; // 0, 1, 2, 3, 4
  final String imageUrl;
  final String? description;

  const ScoreImageItem({
    required this.id,
    required this.title,
    required this.category,
    required this.grade,
    required this.imageUrl,
    this.description,
  });
}

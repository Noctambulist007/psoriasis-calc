class BreakingNews {
  final String id;
  final String title;
  final String? content;
  final String? linkUrl;
  final String badge;
  final int priority;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;

  const BreakingNews({
    required this.id,
    required this.title,
    this.content,
    this.linkUrl,
    required this.badge,
    required this.priority,
    required this.isActive,
    this.startDate,
    this.endDate,
  });
}

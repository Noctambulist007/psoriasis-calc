import 'package:app/domain/model/news/breaking_news.dart';

class BreakingNewsResponse {
  final String id;
  final String title;
  final String? content;
  final String? linkUrl;
  final String? badge;
  final int priority;
  final bool isActive;
  final String? startDate;
  final String? endDate;

  BreakingNewsResponse({
    required this.id,
    required this.title,
    this.content,
    this.linkUrl,
    this.badge,
    required this.priority,
    required this.isActive,
    this.startDate,
    this.endDate,
  });

  factory BreakingNewsResponse.fromJson(Map<String, dynamic> json) {
    return BreakingNewsResponse(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String?,
      linkUrl: json['linkUrl'] as String?,
      badge: json['badge'] as String? ?? 'BREAKING',
      priority: (json['priority'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
    );
  }

  BreakingNews toBreakingNews() {
    return BreakingNews(
      id: id,
      title: title,
      content: content,
      linkUrl: linkUrl,
      badge: badge ?? 'BREAKING',
      priority: priority,
      isActive: isActive,
      startDate: startDate != null ? DateTime.tryParse(startDate!) : null,
      endDate: endDate != null ? DateTime.tryParse(endDate!) : null,
    );
  }
}

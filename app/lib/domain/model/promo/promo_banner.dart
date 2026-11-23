import 'package:app/domain/enum/promo/promo_position.dart';

class PromoBanner {
  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? actionUrl;
  final PromoPosition position;
  final bool isActive;
  final int displayOrder;

  const PromoBanner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.actionUrl,
    required this.position,
    required this.isActive,
    required this.displayOrder,
  });
}

import 'package:app/data/datasource/remote/model/response/promo/promo_banner_response.dart';
import 'package:app/domain/enum/promo/promo_position.dart';
import 'package:app/domain/model/promo/promo_banner.dart';

extension PromoBannerResponseMapper on PromoBannerResponse {
  PromoBanner toPromoBanner() {
    final finalActionUrl = linkUrl ?? actionUrl;
    final finalOrder = (order ?? 0) > 0 ? (order ?? 0) : (displayOrder ?? 0);
    return PromoBanner(
      id: id,
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
      actionUrl: finalActionUrl,
      position: PromoPosition.fromString(position) ?? PromoPosition.homeTop,
      isActive: isActive,
      displayOrder: finalOrder,
    );
  }
}

import 'package:app/domain/model/promo/promo_banner.dart';

abstract class PromoRepository {
  Future<List<PromoBanner>> getBanners({String? position, bool activeOnly = true});
}

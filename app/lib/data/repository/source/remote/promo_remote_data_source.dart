import 'package:app/domain/model/promo/promo_banner.dart';

abstract class PromoRemoteDataSource {
  Future<List<PromoBanner>> getBanners({String? position, bool activeOnly = true});
}

import 'package:app/data/datasource/remote/api/promo_api.dart';
import 'package:app/data/repository/source/remote/promo_remote_data_source.dart';
import 'package:app/domain/model/promo/promo_banner.dart';

class PromoRemoteDataSourceImpl extends PromoRemoteDataSource {
  final PromoApi _promoApi;

  PromoRemoteDataSourceImpl({required PromoApi promoApi}) : _promoApi = promoApi;

  @override
  Future<List<PromoBanner>> getBanners({String? position, bool activeOnly = true}) =>
      _promoApi.getBanners(position: position, activeOnly: activeOnly);
}

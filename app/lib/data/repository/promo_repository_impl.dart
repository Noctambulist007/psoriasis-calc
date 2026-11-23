import 'package:app/data/repository/source/remote/promo_remote_data_source.dart';
import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/domain/repository/promo_repository.dart';

class PromoRepositoryImpl implements PromoRepository {
  final PromoRemoteDataSource promoRemoteDataSource;

  PromoRepositoryImpl({required this.promoRemoteDataSource});

  @override
  Future<List<PromoBanner>> getBanners({String? position, bool activeOnly = true}) =>
      promoRemoteDataSource.getBanners(position: position, activeOnly: activeOnly);
}

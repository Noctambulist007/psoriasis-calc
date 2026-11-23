import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/domain/repository/promo_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetPromoBannersUseCase {
  final PromoRepository _promoRepository;

  GetPromoBannersUseCase({required PromoRepository promoRepository})
      : _promoRepository = promoRepository;

  Future<Result<List<PromoBanner>>> call({String? position, bool activeOnly = true}) async {
    return await _promoRepository
        .getBanners(position: position, activeOnly: activeOnly)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}

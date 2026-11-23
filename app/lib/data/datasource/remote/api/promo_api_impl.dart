import 'package:app/data/datasource/remote/api/promo_api.dart';
import 'package:app/data/datasource/remote/model/response/promo/promo_banner_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/promo/promo_banner_mapper.dart';
import 'package:app/domain/model/promo/promo_banner.dart';

class PromoApiImpl extends PromoApi {
  final ApiClient _client;
  static const String promoUrl = '/promo';

  PromoApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<PromoBanner>> getBanners({String? position, bool activeOnly = true}) async {
    try {
      final queryParams = <String, dynamic>{'activeOnly': activeOnly};
      if (position != null) queryParams['position'] = position;

      final response = await _client.get<List<dynamic>, List<PromoBanner>>(
        path: promoUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => PromoBannerResponse.fromJson(e as Map<String, dynamic>).toPromoBanner())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}

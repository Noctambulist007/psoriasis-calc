import 'package:flutter_riverpod/legacy.dart';
import 'package:app/domain/enum/promo/promo_position.dart';
import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/domain/usecase/news/get_breaking_news_use_case.dart';
import 'package:app/domain/usecase/promo/get_promo_banners_use_case.dart';
import 'package:app/domain/util/result.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/screen/home/state/home_ui_state.dart';

class HomeNotifier extends StateNotifier<HomeUiState> {
  PromoBanner? activePopupBanner;
  bool _hasShownPopup = false;

  HomeNotifier() : super(const HomeUiState.loading()) {
    init();
  }

  Future<void> init() async {
    await fetchHomeData();
  }

  Future<void> fetchHomeData() async {
    state = const HomeUiState.loading();

    final promoUseCase = getIt<GetPromoBannersUseCase>();
    final newsUseCase = getIt<GetBreakingNewsUseCase>();

    final results = await Future.wait([
      promoUseCase(),
      newsUseCase.execute(activeOnly: true),
    ]);

    final promoResult = results[0] as Result<List<PromoBanner>>;
    final newsResult = results[1] as Result<List<BreakingNews>>;

    bool promoFailed = false;
    bool newsFailed = false;
    String errorMsg = '';

    final banners = promoResult.when(
      success: (list) => list,
      failure: (f) {
        promoFailed = true;
        errorMsg = f.message;
        return <PromoBanner>[];
      },
    );

    final newsList = newsResult.when(
      success: (list) => list,
      failure: (f) {
        newsFailed = true;
        if (errorMsg.isEmpty) errorMsg = f.message;
        return <BreakingNews>[];
      },
    );

    if (promoFailed && newsFailed) {
      state = HomeUiState.error(errorMsg.isNotEmpty ? errorMsg : 'Failed to connect to server.');
      return;
    }

    if (!_hasShownPopup) {
      activePopupBanner = banners
          .where((b) => b.isActive && b.position == PromoPosition.popup)
          .firstOrNull;
    }

    state = HomeUiState.success(
      banners: banners,
      breakingNews: newsList,
    );
  }

  void markPopupShown() {
    _hasShownPopup = true;
    activePopupBanner = null;
  }
}


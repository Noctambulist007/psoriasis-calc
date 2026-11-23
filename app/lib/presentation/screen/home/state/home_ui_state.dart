import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/model/promo/promo_banner.dart';

part 'home_ui_state.freezed.dart';

@freezed
class HomeUiState with _$HomeUiState {
  const factory HomeUiState.initial() = InitialState;
  const factory HomeUiState.loading() = LoadingState;
  const factory HomeUiState.success({
    required List<PromoBanner> banners,
    @Default([]) List<BreakingNews> breakingNews,
  }) = SuccessState;
  const factory HomeUiState.error(String message) = ErrorState;
}

import 'package:flutter_riverpod/legacy.dart';

// Font Size Provider (default 15.0 pt, range 12.0 - 24.0 pt)
class GuideFontSizeNotifier extends StateNotifier<double> {
  GuideFontSizeNotifier() : super(15.0);

  static const double minFontSize = 12.0;
  static const double maxFontSize = 24.0;
  static const double defaultFontSize = 15.0;

  void increase() {
    if (state < maxFontSize) {
      state = (state + 1.5).clamp(minFontSize, maxFontSize);
    }
  }

  void decrease() {
    if (state > minFontSize) {
      state = (state - 1.5).clamp(minFontSize, maxFontSize);
    }
  }

  void reset() {
    state = defaultFontSize;
  }

  void setFontSize(double size) {
    state = size.clamp(minFontSize, maxFontSize);
  }
}

final guideFontSizeProvider = StateNotifierProvider.autoDispose<GuideFontSizeNotifier, double>(
  (ref) => GuideFontSizeNotifier(),
);

// Auto Scroll State Model
class AutoScrollState {
  final bool isScrolling;
  final double speed; // 1.0x, 1.5x, 2.0x, 2.5x

  const AutoScrollState({
    this.isScrolling = false,
    this.speed = 1.0,
  });

  AutoScrollState copyWith({
    bool? isScrolling,
    double? speed,
  }) {
    return AutoScrollState(
      isScrolling: isScrolling ?? this.isScrolling,
      speed: speed ?? this.speed,
    );
  }
}

// Auto Scroll StateNotifier Provider
class AutoScrollNotifier extends StateNotifier<AutoScrollState> {
  AutoScrollNotifier() : super(const AutoScrollState());

  void toggleAutoScroll() {
    state = state.copyWith(isScrolling: !state.isScrolling);
  }

  void startAutoScroll() {
    state = state.copyWith(isScrolling: true);
  }

  void stopAutoScroll() {
    state = state.copyWith(isScrolling: false);
  }

  void cycleSpeed() {
    double nextSpeed;
    if (state.speed == 1.0) {
      nextSpeed = 1.5;
    } else if (state.speed == 1.5) {
      nextSpeed = 2.0;
    } else if (state.speed == 2.0) {
      nextSpeed = 2.5;
    } else {
      nextSpeed = 1.0;
    }
    state = state.copyWith(speed: nextSpeed);
  }

  void setSpeed(double speed) {
    state = state.copyWith(speed: speed);
  }
}

final guideAutoScrollProvider = StateNotifierProvider.autoDispose<AutoScrollNotifier, AutoScrollState>(
  (ref) => AutoScrollNotifier(),
);

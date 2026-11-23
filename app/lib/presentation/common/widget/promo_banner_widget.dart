import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/domain/enum/promo/promo_position.dart';
import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

class PromoBannerIndexNotifier extends StateNotifier<int> {
  PromoBannerIndexNotifier() : super(0);

  void setIndex(int index) {
    state = index;
  }
}

final promoBannerIndexProvider =
    StateNotifierProvider.autoDispose<PromoBannerIndexNotifier, int>(
  (ref) => PromoBannerIndexNotifier(),
);

class PromoBannerWidget extends ConsumerWidget {
  final List<PromoBanner> banners;

  const PromoBannerWidget({super.key, required this.banners});

  Future<void> _handleBannerTap(PromoBanner banner) async {
    if (banner.actionUrl != null && banner.actionUrl!.isNotEmpty) {
      final Uri uri = Uri.parse(banner.actionUrl!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayBanners = banners.where((b) => b.position != PromoPosition.popup).toList();
    if (displayBanners.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentIndex = ref.watch(promoBannerIndexProvider);

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: displayBanners.length,
          options: CarouselOptions(
            height: 148,
            autoPlay: displayBanners.length > 1,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 650),
            autoPlayCurve: Curves.easeInOutCubic,
            enlargeCenterPage: false,
            viewportFraction: 1.0,
            onPageChanged: (index, reason) {
              ref.read(promoBannerIndexProvider.notifier).setIndex(index);
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final banner = displayBanners[index];
            final fullImageUrl = AppConstants.resolveImageUrl(banner.imageUrl);
            final isNetworkImg = fullImageUrl.startsWith('http');

            // Categorized clinical gradients
            final List<Color> gradientColors = switch (banner.position) {
              PromoPosition.hero => const [Color(0xFF083344), Color(0xFF0369A1)],
              PromoPosition.sidebar => const [Color(0xFF064E3B), Color(0xFF0F766E)],
              _ => const [Color(0xFF1E1B4B), Color(0xFF4338CA)],
            };

            final String positionLabel = switch (banner.position) {
              PromoPosition.hero => 'CLINICAL UPDATE',
              PromoPosition.sidebar => 'CLINICAL GUIDELINE',
              _ => 'FEATURE SPOTLIGHT',
            };

            final IconData watermarkIcon = switch (banner.position) {
              PromoPosition.hero => Icons.health_and_safety_rounded,
              PromoPosition.sidebar => Icons.menu_book_rounded,
              _ => Icons.insights_rounded,
            };

            return GestureDetector(
              onTap: () => _handleBannerTap(banner),
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors.first.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Background image if valid with dark gradient scrim
                    if (isNetworkImg)
                      Positioned.fill(
                        child: ShaderMask(
                          shaderCallback: (rect) {
                            return LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.black.withValues(alpha: 0.85),
                                Colors.black.withValues(alpha: 0.45),
                              ],
                            ).createShader(rect);
                          },
                          blendMode: BlendMode.dstIn,
                          child: Image.network(
                            fullImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),

                    // Translucent decorative watermark on the right
                    Positioned(
                      right: -10,
                      bottom: -15,
                      child: Icon(
                        watermarkIcon,
                        size: 110,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),

                    // Content layout
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Header: Category Pill & Action
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  positionLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              if (banner.actionUrl != null &&
                                  banner.actionUrl!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.20),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Learn More',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 11,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),

                          // Text Section: Title & Subtitle
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                banner.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black38,
                                      offset: Offset(0, 1),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              if (banner.subtitle != null &&
                                  banner.subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  banner.subtitle!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.90),
                                    fontSize: 12,
                                    height: 1.3,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black26,
                                        offset: Offset(0, 1),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (displayBanners.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: displayBanners.asMap().entries.map((entry) {
              final isSelected = currentIndex == entry.key;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: isSelected ? 20.0 : 6.0,
                height: 5.0,
                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.primaryBlue.withValues(alpha: 0.22),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

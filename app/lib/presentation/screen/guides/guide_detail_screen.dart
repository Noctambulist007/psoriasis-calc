import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/presentation/common/widget/error_view.dart';
import 'package:app/presentation/common/widget/loading_view.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/guides/notifier/guide_reader_provider.dart';
import 'package:app/presentation/screen/guides/notifier/provider.dart';
import 'package:app/presentation/screen/guides/state/guide_detail_ui_state.dart';
import 'package:app/presentation/theme/color.dart';

class GuideDetailScreen extends ConsumerStatefulWidget {
  final String slug;

  const GuideDetailScreen({super.key, required this.slug});

  @override
  ConsumerState<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends ConsumerState<GuideDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _showReaderToolbar = true;

  @override
  void dispose() {
    _stopAutoScroll();
    _scrollController.dispose();
    super.dispose();
  }

  void _startAutoScroll(double speedMultiplier) {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!_scrollController.hasClients) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (currentScroll >= maxScroll) {
        ref.read(guideAutoScrollProvider.notifier).stopAutoScroll();
        _stopAutoScroll();
        return;
      }

      final step = 1.1 * speedMultiplier;
      _scrollController.jumpTo(currentScroll + step);
    });
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  bool _isHtml(String text) {
    return text.contains('<') && text.contains('>');
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(guideDetailNotifierProvider(widget.slug));
    final fontSize = ref.watch(guideFontSizeProvider);
    final autoScrollState = ref.watch(guideAutoScrollProvider);

    // Synchronize auto scroll timer with Riverpod state
    ref.listen(guideAutoScrollProvider, (prev, next) {
      if (next.isScrolling) {
        _startAutoScroll(next.speed);
      } else {
        _stopAutoScroll();
      }
    });

    return uiState.when(
      initial: () => Scaffold(
        appBar: AppBar(title: const Text('Medical Guide')),
        body: const LoadingView(message: 'Loading guide article...'),
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Medical Guide')),
        body: const LoadingView(message: 'Loading guide article...'),
      ),
      error: (message) => Scaffold(
        appBar: AppBar(title: const Text('Medical Guide')),
        body: ErrorView(
          message: message,
          onRetry: () => ref.read(guideDetailNotifierProvider(widget.slug).notifier).fetchGuide(),
        ),
      ),
      success: (guide) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(guide.title),
            actions: [
              // Toggle Reader Controls Panel
              IconButton(
                icon: Icon(
                  _showReaderToolbar ? CupertinoIcons.textformat : CupertinoIcons.textformat_alt,
                  color: _showReaderToolbar ? AppColors.primaryBlue : AppColors.textSecondary,
                ),
                tooltip: 'Reader Controls',
                onPressed: () {
                  setState(() {
                    _showReaderToolbar = !_showReaderToolbar;
                  });
                },
              ),
              // Auto Scroll Quick Action
              IconButton(
                icon: Icon(
                  autoScrollState.isScrolling ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                  color: autoScrollState.isScrolling ? Colors.redAccent : AppColors.primaryBlue,
                ),
                tooltip: autoScrollState.isScrolling ? 'Pause Auto Scroll' : 'Start Auto Scroll',
                onPressed: () {
                  ref.read(guideAutoScrollProvider.notifier).toggleAutoScroll();
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: autoScrollState.isScrolling ? Colors.redAccent : AppColors.primaryBlue,
            foregroundColor: Colors.white,
            icon: Icon(
              autoScrollState.isScrolling ? CupertinoIcons.pause_fill : CupertinoIcons.play_arrow_solid,
              size: 18,
            ),
            label: Text(
              autoScrollState.isScrolling
                  ? 'Pause (${autoScrollState.speed}x)'
                  : 'Auto Scroll',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            onPressed: () {
              ref.read(guideAutoScrollProvider.notifier).toggleAutoScroll();
            },
          ),
          body: Column(
            children: [
              // Interactive Reader Controls Panel (Font Scaling & Auto Scroll Speed)
              AnimatedContainer(
                duration: AppMotion.fast,
                height: _showReaderToolbar ? 62 : 0,
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Font Size Controls (A- / Value / A+)
                        Row(
                          children: [
                            const Text('Font:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                            const SizedBox(width: 6),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                              icon: const Icon(CupertinoIcons.minus, size: 18, color: AppColors.primaryBlue),
                              tooltip: 'Decrease Font',
                              onPressed: () => ref.read(guideFontSizeProvider.notifier).decrease(),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlueLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${fontSize.toStringAsFixed(1)} pt',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryBlue),
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                              icon: const Icon(CupertinoIcons.plus, size: 18, color: AppColors.primaryBlue),
                              tooltip: 'Increase Font',
                              onPressed: () => ref.read(guideFontSizeProvider.notifier).increase(),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(4),
                              icon: const Icon(CupertinoIcons.refresh, size: 16, color: AppColors.textMuted),
                              tooltip: 'Reset Font Size',
                              onPressed: () => ref.read(guideFontSizeProvider.notifier).reset(),
                            ),
                          ],
                        ),

                        // Auto Scroll Speed Controls
                        Row(
                          children: [
                            const Text('Speed:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => ref.read(guideAutoScrollProvider.notifier).cycleSpeed(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: autoScrollState.isScrolling ? Colors.redAccent.withValues(alpha: 0.15) : AppColors.background,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: autoScrollState.isScrolling ? Colors.redAccent : AppColors.cardBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '${autoScrollState.speed}x',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: autoScrollState.isScrolling ? Colors.redAccent : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      CupertinoIcons.chevron_down,
                                      size: 11,
                                      color: autoScrollState.isScrolling ? Colors.redAccent : AppColors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Article Body View with Scroll Controller & Notification Listener
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is UserScrollNotification && autoScrollState.isScrolling) {
                      ref.read(guideAutoScrollProvider.notifier).stopAutoScroll();
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20.0),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: AppMotion.slow,
                      curve: AppMotion.enter,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(offset: Offset(0, (1 - value) * 12), child: child),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (guide.category != null)
                            Chip(
                              label: Text(
                                guide.category!,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              backgroundColor: AppColors.primaryBlue,
                            ),
                          const SizedBox(height: 12),
                          Text(
                            guide.title,
                            style: TextStyle(
                              fontSize: fontSize + 7,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            guide.summary,
                            style: TextStyle(
                              fontSize: fontSize - 1,
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const Divider(height: 32),
                          _isHtml(guide.contentHtml)
                              ? Html(
                                  data: guide.contentHtml,
                                  style: {
                                    "body": Style(
                                      fontSize: FontSize(fontSize),
                                      lineHeight: const LineHeight(1.6),
                                      color: AppColors.textPrimary,
                                      margin: Margins.zero,
                                      padding: HtmlPaddings.zero,
                                    ),
                                    "h1": Style(fontSize: FontSize(fontSize + 6), fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    "h2": Style(fontSize: FontSize(fontSize + 4), fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    "h3": Style(fontSize: FontSize(fontSize + 2), fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    "h4": Style(fontSize: FontSize(fontSize + 1), fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                    "p": Style(fontSize: FontSize(fontSize), lineHeight: const LineHeight(1.6), color: AppColors.textPrimary),
                                    "li": Style(fontSize: FontSize(fontSize), lineHeight: const LineHeight(1.5), color: AppColors.textPrimary),
                                  },
                                )
                              : MarkdownBody(
                                  data: guide.contentHtml,
                                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                                    p: TextStyle(fontSize: fontSize, height: 1.6, color: AppColors.textPrimary),
                                    h1: TextStyle(fontSize: fontSize + 6, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    h2: TextStyle(fontSize: fontSize + 4, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                    h3: TextStyle(fontSize: fontSize + 2, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                  ),
                                ),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

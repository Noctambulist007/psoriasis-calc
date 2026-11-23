import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/presentation/common/widget/empty_view.dart';
import 'package:app/presentation/common/widget/error_view.dart';
import 'package:app/presentation/common/widget/loading_view.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/scoring_reference/notifier/provider.dart';
import 'package:app/presentation/screen/scoring_reference/state/scoring_reference_ui_state.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

class ScoringReferenceScreen extends ConsumerWidget {
  const ScoringReferenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScoringReferenceUiState state = ref.watch(scoringReferenceNotifierProvider);

    final body = state.when(
      initial: () => const LoadingView(message: 'Loading Scoring Reference Gallery...'),
      loading: () => const LoadingView(message: 'Loading Scoring Reference Gallery...'),
      success: (images, selectedCategory) => _ScoringReferenceContentView(
        images: images,
        selectedCategory: selectedCategory,
      ),
      error: (message) => ErrorView(
        message: message,
        onRetry: () => ref.read(scoringReferenceNotifierProvider.notifier).fetchImages(),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.read(scoringReferenceNotifierProvider.notifier).fetchImages(),
        child: body,
      ),
    );
  }
}

class _ScoringReferenceContentView extends ConsumerWidget {
  final List<ScoreImageItem> images;
  final String? selectedCategory;

  const _ScoringReferenceContentView({
    required this.images,
    this.selectedCategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(scoringReferenceNotifierProvider.notifier);

    final categories = ['All', 'Erythema', 'Induration', 'Desquamation', 'Area', 'NAPSI'];

    return Column(
      children: [
        // Category Chips Bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final isSelected = (cat == 'All' && selectedCategory == null) || selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    onSelected: (_) => notifier.selectCategory(cat == 'All' ? null : cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Reference Images Grid
        Expanded(
          child: images.isEmpty
              ? const EmptyView(
                  title: 'No reference images found',
                  subtitle: 'Try selecting another scoring sign category.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    final item = images[index];
                    return StaggeredEntrance(
                      index: index,
                      step: const Duration(milliseconds: 35),
                      child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final fullUrl = AppConstants.resolveImageUrl(item.imageUrl);
                                return Container(
                                  width: double.infinity,
                                  color: AppColors.primarySurface.withValues(alpha: 0.05),
                                  child: fullUrl.startsWith('http')
                                      ? Image.network(
                                          fullUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 48, color: AppColors.textMuted),
                                        )
                                      : Image.asset(
                                          fullUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 48, color: AppColors.textMuted),
                                        ),
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlueLight,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${item.category} • Grade ${item.grade}',
                                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                if (item.description != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

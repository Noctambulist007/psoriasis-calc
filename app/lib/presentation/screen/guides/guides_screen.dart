import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/domain/model/content/medical_guide.dart';
import 'package:app/presentation/common/widget/empty_view.dart';
import 'package:app/presentation/common/widget/error_view.dart';
import 'package:app/presentation/common/widget/loading_view.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/guides/notifier/provider.dart';
import 'package:app/presentation/screen/guides/state/guides_ui_state.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/routes.dart';

class GuidesScreen extends ConsumerWidget {
  const GuidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GuidesUiState state = ref.watch(guidesNotifierProvider);

    final body = state.when(
      initial: () => const LoadingView(message: 'Loading Medical Guides...'),
      loading: () => const LoadingView(message: 'Loading Medical Guides...'),
      success: (guides, searchQuery, selectedCategory) => _GuidesContentView(
        guides: guides,
        searchQuery: searchQuery,
        selectedCategory: selectedCategory,
      ),
      error: (message) => ErrorView(
        message: message,
        onRetry: () => ref.read(guidesNotifierProvider.notifier).fetchGuides(),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: Navigator.canPop(context)
          ? AppBar(
              title: const Text(
                'Clinical Guides & Protocols',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              backgroundColor: Colors.white,
              elevation: 0.5,
              leading: IconButton(
                icon: const Icon(CupertinoIcons.back, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.read(guidesNotifierProvider.notifier).fetchGuides(),
        child: body,
      ),
    );
  }
}

class _GuidesContentView extends ConsumerWidget {
  final List<MedicalGuide> guides;
  final String searchQuery;
  final String? selectedCategory;

  const _GuidesContentView({
    required this.guides,
    required this.searchQuery,
    this.selectedCategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(guidesNotifierProvider.notifier);

    final categories = guides.map((e) => e.category ?? 'General').toSet().toList();

    final filteredGuides = guides.where((guide) {
      final matchesSearch = searchQuery.isEmpty ||
          guide.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          guide.summary.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory = selectedCategory == null || guide.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Column(
      children: [
        // Search & Category Filter Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                onChanged: (val) => notifier.updateSearch(val),
                decoration: InputDecoration(
                  hintText: 'Search medical articles & protocols...',
                  prefixIcon: const Icon(CupertinoIcons.search, color: AppColors.primaryBlue),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (categories.isNotEmpty) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.primaryBlueLight,
                          checkmarkColor: AppColors.primaryBlue,
                          onSelected: (_) => notifier.selectCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Articles List
        Expanded(
          child: filteredGuides.isEmpty
              ? const EmptyView(
                  title: 'No guides found',
                  subtitle: 'Try searching for another medical topic or clearing filters.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredGuides.length,
                  itemBuilder: (context, index) {
                    final item = filteredGuides[index];
                    return StaggeredEntrance(
                      index: index,
                      step: const Duration(milliseconds: 40),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, Routes.guideDetail, arguments: item.slug);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlueLight,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item.category ?? 'General',
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(CupertinoIcons.clock, size: 14, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${item.readingTimeMinutes} min read',
                                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.title,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: const [
                                    Text('Read Guide', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 13)),
                                    SizedBox(width: 4),
                                    Icon(CupertinoIcons.chevron_right, size: 14, color: AppColors.primaryBlue),
                                  ],
                                ),
                              ],
                            ),
                          ),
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

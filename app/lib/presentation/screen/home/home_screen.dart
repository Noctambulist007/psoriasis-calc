import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:app/domain/model/content/medical_guide.dart';
import 'package:app/domain/model/news/breaking_news.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/presentation/common/widget/breaking_news_ticker_widget.dart';
import 'package:app/presentation/common/widget/popup_promo_dialog.dart';
import 'package:app/presentation/common/widget/promo_banner_widget.dart';
import 'package:app/presentation/common/widget/no_internet_view.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/screen/doctor/state/doctor_ui_state.dart';
import 'package:app/presentation/screen/guides/notifier/provider.dart';
import 'package:app/presentation/screen/guides/state/guides_ui_state.dart';
import 'package:app/presentation/screen/home/notifier/provider.dart';
import 'package:app/presentation/screen/home/state/home_ui_state.dart';
import 'package:app/presentation/screen/patient/add_patient_screen.dart';
import 'package:app/presentation/screen/patient/patient_detail_screen.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/routes.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onLaunchCalculator;
  final VoidCallback? onViewPatients;
  final VoidCallback? onViewGuides;

  const HomeScreen({
    super.key,
    required this.onLaunchCalculator,
    this.onViewPatients,
    this.onViewGuides,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pure Riverpod listener — handles popup promo dialog without any setState
    ref.listen<HomeUiState>(homeNotifierProvider, (previous, next) {
      next.whenOrNull(
        success: (banners, breakingNews) {
          final popupBanner = ref.read(homeNotifierProvider.notifier).activePopupBanner;
          if (popupBanner != null) {
            ref.read(homeNotifierProvider.notifier).markPopupShown();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              PopupPromoDialog.show(context, popupBanner);
            });
          }
        },
      );
    });

    final HomeUiState state = ref.watch(homeNotifierProvider);

    final body = state.when(
      initial: () => Skeletonizer(
        enabled: true,
        child: _HomeContentView(
          banners: const [],
          breakingNews: const [],
          onLaunchCalculator: onLaunchCalculator,
          onViewPatients: onViewPatients,
          onViewGuides: onViewGuides,
        ),
      ),
      loading: () => Skeletonizer(
        enabled: true,
        child: _HomeContentView(
          banners: const [],
          breakingNews: const [],
          onLaunchCalculator: onLaunchCalculator,
          onViewPatients: onViewPatients,
          onViewGuides: onViewGuides,
        ),
      ),
      success: (banners, breakingNews) => _HomeContentView(
        banners: banners,
        breakingNews: breakingNews,
        onLaunchCalculator: onLaunchCalculator,
        onViewPatients: onViewPatients,
        onViewGuides: onViewGuides,
      ),
      error: (msg) => NoInternetView(
        message: msg,
        onRetry: () => ref.read(homeNotifierProvider.notifier).fetchHomeData(),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.read(homeNotifierProvider.notifier).fetchHomeData(),
              ref.read(guidesNotifierProvider.notifier).fetchGuides(),
            ]);
            ref.read(doctorNotifierProvider.notifier).refreshPatients();
          },
          child: body,
        ),
      ),
    );
  }
}

class _HomeContentView extends ConsumerWidget {
  final List<PromoBanner> banners;
  final List<BreakingNews> breakingNews;
  final VoidCallback onLaunchCalculator;
  final VoidCallback? onViewPatients;
  final VoidCallback? onViewGuides;

  const _HomeContentView({
    required this.banners,
    required this.breakingNews,
    required this.onLaunchCalculator,
    this.onViewPatients,
    this.onViewGuides,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctorState = ref.watch(doctorNotifierProvider);
    final guidesState = ref.watch(guidesNotifierProvider);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Breaking News Ticker
          if (breakingNews.isNotEmpty) ...[
            StaggeredEntrance(
              index: 0,
              child: BreakingNewsTickerWidget(newsItems: breakingNews),
            ),
            const SizedBox(height: 14),
          ],

          // 2. Main Hero CTA Card — "Start New Assessment"
          StaggeredEntrance(
            index: 1,
            child: _buildStartAssessmentHeroCard(context),
          ),
          const SizedBox(height: 22),

          // 3. Recent Patients Section
          StaggeredEntrance(
            index: 2,
            child: _buildRecentPatientsSection(context, ref, doctorState),
          ),
          const SizedBox(height: 22),

          // 4. Latest Clinical Guides Section (3 latest guides + See All)
          StaggeredEntrance(
            index: 3,
            child: _buildLatestGuidesSection(context, guidesState),
          ),
          const SizedBox(height: 22),

          // 5. Promo Banners Carousel Section
          if (banners.isNotEmpty) ...[
            StaggeredEntrance(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Clinical Resources & Updates',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PromoBannerWidget(banners: banners),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // 6. PDF Report CTA Banner
          StaggeredEntrance(
            index: 5,
            child: _buildPdfCtaBanner(context),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HERO CTA CARD — "Start New Assessment"
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildStartAssessmentHeroCard(BuildContext context) {
    return PressableScale(
      onTap: () {
        HapticFeedback.selectionClick();
        onLaunchCalculator();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.glowShadow(AppColors.primaryBlue),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 72,
              height: 60,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add,
                        color: AppColors.primaryBlue,
                        size: 32,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueDark,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.calculate_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Start New Assessment',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Calculate PASI, BSA, and NAPSI\nlongitudinal scores in minutes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // RECENT PATIENTS SECTION
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildRecentPatientsSection(
    BuildContext context,
    WidgetRef ref,
    DoctorUiState doctorState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Text(
                  'Recent Patients',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            if (onViewPatients != null)
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onViewPatients!();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(CupertinoIcons.chevron_forward, size: 13, color: AppColors.primaryBlue),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        doctorState.when(
          loading: () => Container(
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          unauthenticated: () => _buildUnauthenticatedPatientsBanner(context, ref),
          error: (msg) => _buildRecentPatientsEmptyCard(
            context,
            ref,
            title: 'Unable to load patients',
            subtitle: 'Please check connection or try refreshing.',
          ),
          authenticated: (doctor, patients, searchQuery) {
            if (patients.isEmpty) {
              return _buildRecentPatientsEmptyCard(
                context,
                ref,
                title: 'No Patients Registered Yet',
                subtitle: 'Add your first psoriasis patient to begin tracking 16-week matrix sheets.',
                showAddButton: true,
              );
            }

            // Display top 3 recent patients
            final recentList = patients.take(3).toList();
            return Column(
              children: <Widget>[
                for (final p in recentList) _buildRecentPatientCard(context, p),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentPatientCard(BuildContext context, Patient patient) {
    final int visitCount = patient.assessments?.length ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => PatientDetailScreen.open(context, patient.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.primaryBlueLight,
                  child: Text(
                    patient.name.isNotEmpty ? patient.name[0].toUpperCase() : 'P',
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              patient.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (patient.gender != null && patient.gender!.isNotEmpty) ...[
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                patient.gender!.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (patient.category != null && patient.category!.isNotEmpty) ...[
                            Text(
                              patient.category!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(width: 6),
                            const Text('•', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            visitCount > 0 ? '$visitCount visits' : '0 visits',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(CupertinoIcons.chevron_forward, size: 14, color: Color(0xFFCBD5E1)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentPatientsEmptyCard(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    bool showAddButton = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          if (showAddButton) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                final created = await AddPatientScreen.open(context);
                if (created == true) {
                  ref.read(doctorNotifierProvider.notifier).refreshPatients();
                }
              },
              icon: const Icon(CupertinoIcons.person_add_solid, size: 15),
              label: const Text('Add Patient', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnauthenticatedPatientsBanner(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBlueLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryBlueBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.lock_shield_fill, color: AppColors.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Doctor Sign-In Required',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Log in to view patients and longitudinal matrix sheets.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(0, 32),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pushNamed(context, Routes.auth);
            },
            child: const Text('Log In', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // LATEST CLINICAL GUIDES SECTION (3 items + See All)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildLatestGuidesSection(BuildContext context, GuidesUiState guidesState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Text(
                  'Clinical Guides & Protocols',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            if (onViewGuides != null)
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onViewGuides!();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(CupertinoIcons.chevron_forward, size: 13, color: AppColors.primaryBlue),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        guidesState.when(
          initial: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          error: (msg) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text('Unable to load clinical guides: $msg', style: const TextStyle(fontSize: 12)),
          ),
          success: (guides, searchQuery, selectedCategory) {
            if (guides.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Center(
                  child: Text('No guides published yet.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ),
              );
            }

            // Up to 3 guides
            final latestGuides = guides.take(3).toList();
            return Column(
              children: <Widget>[
                for (final g in latestGuides) _buildGuideItemCard(context, g),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGuideItemCard(BuildContext context, MedicalGuide guide) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.pushNamed(context, Routes.guideDetail, arguments: guide.slug);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(CupertinoIcons.book_fill, color: AppColors.primaryBlue, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (guide.category != null && guide.category!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            guide.category!,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        guide.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        guide.summary,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(CupertinoIcons.chevron_forward, size: 14, color: Color(0xFFCBD5E1)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // PDF REPORT CTA BANNER
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildPdfCtaBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryBlueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBlueBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primaryBlueBorder),
            ),
            child: const Icon(
              CupertinoIcons.doc_richtext,
              color: AppColors.primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clinical Assessment Report',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Document severity indices, BSA distribution & treatment metrics.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              onLaunchCalculator();
            },
            child: const Text(
              'Start',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/cards/clinic_tile.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../profile/cubit/profile_cubits.dart';
import '../cubit/home_cubit.dart';
import '../widgets/home_banners.dart';
import '../widgets/home_clinics_header.dart';
import '../widgets/home_hero.dart';
import '../widgets/home_layout.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/home_widgets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../offers/widgets/offer_sheet.dart';

/// B1-Home (+ B1-Filtered, B2 sort menu, B3 filter sheet).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // HomeCubit is app-level: the splash loads it after sign-in.
    // The server sends both languages: switch the shown texts without a
    // new request when the app language changes (the tab stays alive).
    return BlocListener<AppLocaleCubit, Locale>(
      listenWhen: (a, b) => a.languageCode != b.languageCode,
      listener: (context, locale) =>
          context.read<HomeCubit>().relocalize(locale.languageCode),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (state.status) {
                  HomeStatus.loading => const HomeSkeleton(
                    key: ValueKey('skeleton'),
                  ),
                  HomeStatus.failure => _HomeFailure(
                    key: const ValueKey('failure'),
                    offline: state.offline,
                  ),
                  HomeStatus.ready => _HomeBody(
                    key: const ValueKey('body'),
                    state: state,
                  ),
                },
              ),
              // Keeps scrolled content from running under the status bar
              // (the blue of the hero's top edge).
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: top,
                child: const ColoredBox(color: AppColors.heroTop),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeFailure extends StatelessWidget {
  const _HomeFailure({super.key, required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: AppErrorView(
            offline: offline,
            onRetry: () => context.read<HomeCubit>().load(),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({super.key, required this.state});

  final HomeState state;

  void _openClinic(BuildContext context, String id) =>
      context.push('${AppRoutes.clinic}?id=$id');

  @override
  Widget build(BuildContext context) {
    final feed = state.feed!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final next = feed.nextAppointment;
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => context.read<HomeCubit>().load(),
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              // Not the sideways rows: only the page's own scrolling.
              if (n.depth == 0 && n.metrics.extentAfter < 300) {
                context.read<HomeCubit>().loadMore();
              }
              return false;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: bottomInset + 96),
              children: [
                HomeHero(
                  greeting: feed.greeting,
                  name:
                      context.select(
                        (ProfileCubit c) => c.state.profile?.firstName,
                      ) ??
                      feed.firstName,
                  unread: feed.hasUnreadNotifications,
                ),
                if (next != null)
                  HomePadded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s16),
                      child: NextAppointmentCard(
                        appointment: next,
                        onTap: () => context.go(AppRoutes.appointments),
                      ),
                    ),
                  ),
                if (feed.banners.isNotEmpty) ...[
                  SizedBox(
                    height: next == null ? AppSpacing.s8 : AppSpacing.s12,
                  ),
                  HomeBanners(
                    banners: feed.banners,
                    onTap: (b) => _openClinic(context, b.clinicId),
                  ),
                ],
                if (feed.offers.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s16),
                  HomePadded(
                    child: AppSectionHeader(
                      context.l10n.commonOffers,
                      action: context.l10n.homeSeeAll,
                      onAction: () => context.push(AppRoutes.offers),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  HomeHScroll(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                    ),
                    children: [
                      for (final o in feed.offers)
                        OfferCoupon(
                          offer: o,
                          compact: true,
                          width: 178,
                          onTap: () => openOffer(context, o),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                HomePadded(child: HomeClinicsHeader(state: state)),
                const SizedBox(height: AppSpacing.s8),
                if (state.refreshing)
                  const HomePadded(child: LinearProgressIndicator()),
                HomePadded(
                  child: state.clinics.isEmpty
                      ? const _NoClinics()
                      : AppList(
                          radius: AppRadius.list,
                          horizontal: AppSpacing.s12,
                          children: [
                            for (final c in state.clinics)
                              ClinicTile(
                                clinic: c,
                                dense: true,
                                onTap: () => _openClinic(context, c.id),
                              ),
                          ],
                        ),
                ),
                if (state.loadingMore)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          end: AppSpacing.s16,
          bottom: bottomInset + AppSpacing.s14,
          child: const AskButton(),
        ),
      ],
    );
  }
}

/// `.empty`: shown when the filter leaves no clinic.
class _NoClinics extends StatelessWidget {
  const _NoClinics();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: 40,
      horizontal: AppSpacing.s10,
    ),
    child: Text(
      context.l10n.homeNoClinics,
      textAlign: TextAlign.center,
      style: AppText.body.copyWith(color: AppColors.hint),
    ),
  );
}

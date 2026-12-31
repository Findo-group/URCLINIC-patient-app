import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_sort_sheet.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/offers_cubit.dart';
import '../widgets/offers_filter_sheet.dart';
import '../widgets/offers_skeleton.dart';
import '../widgets/offers_sort_label.dart';
import '../widgets/offer_sheet.dart';

/// B4-Offers, or B4-Offers-FromClinic when [clinicId] set
/// (+ B4-Offers-Filtered, B5 filter sheet, B6 sort sheet).
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key, this.clinicId});

  final String? clinicId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          OffersCubit(c.read<ClinicRepository>(), clinicId: clinicId),
      child: const _OffersView(),
    );
  }
}

class _OffersView extends StatelessWidget {
  const _OffersView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(title: context.l10n.offersTitle),
          Expanded(
            child: BlocBuilder<OffersCubit, OffersState>(
              builder: (context, state) => _LoadMoreOnScroll(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s4,
                    AppSpacing.s16,
                    AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    switch (state.status) {
                      OffersStatus.loading => const OffersSkeleton(),
                      OffersStatus.failure => AppErrorView(
                        offline: state.offline,
                        onRetry: cubit.load,
                      ),
                      OffersStatus.ready => _OffersBody(state: state),
                    },
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for the next page as the end of the list comes near.
class _LoadMoreOnScroll extends StatelessWidget {
  const _LoadMoreOnScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) {
            context.read<OffersCubit>().loadMore();
          }
          return false;
        },
        child: child,
      );
}

/// Filter and sort buttons, the chosen values, and the offers (or why there
/// are none).
class _OffersBody extends StatelessWidget {
  const _OffersBody({required this.state});

  final OffersState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    final copy = context.l10n;
    final offers = state.offers;
    final nothingLive = state.total == 0 && state.filter.isEmpty;
    if (nothingLive && !state.refreshing) return _Empty(copy.offersNoLive);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            AppChip(
              filterLabel(context, state.filter.count),
              compact: true,
              leading: AppIcons.filter,
              onTap: () async {
                final f = await showOffersFilterSheet(
                  context,
                  state: state,
                  countFor: cubit.countFor,
                );
                if (f != null) cubit.applyFilter(f);
              },
            ),
            AppChip(
              copy.offersSortLabel(state.sort.label(context)),
              compact: true,
              trailing: AppIcons.chevronDown,
              onTap: () async {
                final s = await showAppSortSheet<OffersSort>(
                  context,
                  title: copy.offersSortTitle,
                  selected: state.sort,
                  options: [
                    for (final s in OffersSort.values) (s, s.label(context)),
                  ],
                );
                if (s != null) cubit.setSort(s);
              },
            ),
          ],
        ),
        if (!state.filter.isEmpty)
          Wrap(
            spacing: AppSpacing.s6,
            runSpacing: AppSpacing.s6,
            children: [
              for (final v in state.filter.values)
                AppChip(
                  v.name,
                  on: true,
                  trailing: AppIcons.close,
                  semanticLabel: copy.commonRemove(v.name),
                  onTap: () => cubit.removeValue(v),
                ),
            ],
          ),
        if (state.refreshing) const LinearProgressIndicator(),
        if (offers.isEmpty && !state.refreshing)
          _Empty(
            copy.offersNoMatch,
            action: AppLink(
              copy.offersClearFilter,
              bold: true,
              onTap: () => cubit.applyFilter(const OffersFilter()),
            ),
          )
        else
          for (final o in offers)
            OfferCoupon(
              offer: o,
              width: null,
              flat: true,
              dateStyle: OfferDateStyle.clinicAndUntil,
              onTap: () => openOffer(context, o),
            ),
        if (state.loadingMore) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

/// `.empty`: a grey line, with an optional link under it.
class _Empty extends StatelessWidget {
  const _Empty(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: 40,
      horizontal: AppSpacing.s10,
    ),
    child: Column(
      spacing: AppSpacing.s6,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.hint),
        ),
        ?action,
      ],
    ),
  );
}

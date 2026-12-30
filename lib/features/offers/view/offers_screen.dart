import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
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

/// B4-Offers, or B4-Offers-FromClinic when [clinicId] / [clinicName] set
/// (+ B4-Offers-Filtered, B5 filter sheet, B6 sort sheet).
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key, this.clinicId, this.clinicName});

  final String? clinicId;
  final String? clinicName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => OffersCubit(
        c.read<ClinicRepository>(),
        clinicId: clinicId,
        clinicName: clinicName,
      ),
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
              builder: (context, state) => ListView(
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
        ],
      ),
    );
  }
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
    if (state.source.isEmpty) return _Empty(copy.offersNoLive);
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
                  v,
                  on: true,
                  trailing: AppIcons.close,
                  semanticLabel: copy.commonRemove(v),
                  onTap: () => cubit.removeValue(v),
                ),
            ],
          ),
        if (offers.isEmpty)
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
              onTap: () => context.push('${AppRoutes.clinic}?id=${o.clinicId}'),
            ),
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

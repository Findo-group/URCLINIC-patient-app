import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/home_feed.dart';

/// C1-BeforeTyping (`.empty`): one grey line.
class SearchIdle extends StatelessWidget {
  const SearchIdle({super.key});

  @override
  Widget build(BuildContext context) => _GreyNote(context.l10n.searchIdle);
}

/// "ما في نتائج", with "مسح الفلتر" when a filter is on.
class SearchNoResults extends StatelessWidget {
  const SearchNoResults({super.key, this.onClearFilter});

  /// Null when no filter is on: there is nothing to clear.
  final VoidCallback? onClearFilter;

  @override
  Widget build(BuildContext context) => _GreyNote(
    context.l10n.searchNoResults,
    action: onClearFilter == null
        ? null
        : AppLink(
            context.l10n.offersClearFilter,
            bold: true,
            onTap: onClearFilter,
          ),
  );
}

class _GreyNote extends StatelessWidget {
  const _GreyNote(this.text, {this.action});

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

/// "نتائج البحث" and the kinds of results under it.
class SearchResultsHeading extends StatelessWidget {
  const SearchResultsHeading({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.l10n.searchResultsTitle,
        style: AppText.h2.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      Text(context.l10n.searchResultsTypes, style: AppText.caption),
    ],
  );
}

/// Result card (`.sres`): picture, a small type tag, the name, a grey line
/// and a chevron.
class SearchResultRow extends StatelessWidget {
  const SearchResultRow({super.key, required this.result, required this.onTap});

  final SearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final (tag, icon) = switch (r.type) {
      SearchResultType.doctor => (context.l10n.searchDoctor, AppIcons.user),
      SearchResultType.clinic => (context.l10n.searchClinic, AppIcons.tooth),
      SearchResultType.specialty => (
        context.l10n.searchSpecialty,
        AppIcons.stethoscope,
      ),
      SearchResultType.service => (
        context.l10n.searchService,
        AppIcons.medFile,
      ),
    };
    final line = _subtitle(context, r);
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          _Picture(result: r, icon: icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                _Tag(tag),
                Text(
                  r.title,
                  style: AppText.bodyStrong.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (line != null) Text(line, style: AppText.caption),
              ],
            ),
          ),
          const AppIcon(AppIcons.chevron, size: 18, color: AppColors.hint),
        ],
      ),
    );
  }
}

/// A doctor photo (round) or a clinic logo; a tile with an icon for a
/// speciality or service, or when there is no picture.
class _Picture extends StatelessWidget {
  const _Picture({required this.result, required this.icon});

  final SearchResult result;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final r = result;
    return switch (r.type) {
      SearchResultType.doctor => AppThumb(
        size: 56,
        radius: 28,
        imageUrl: r.imageUrl,
        placeholder: AppIcons.user,
      ),
      SearchResultType.clinic => AppThumb(
        size: 56,
        radius: 16,
        imageUrl: r.imageUrl,
      ),
      _ => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.page,
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        alignment: Alignment.center,
        child: AppIcon(icon, size: 24, color: AppColors.blue),
      ),
    };
  }
}

/// `.tag`: small blue pill with the result type.
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
    decoration: BoxDecoration(
      color: AppColors.insSoft,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      label,
      style: AppText.caption.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.blue,
      ),
    ),
  );
}

/// Second line of a result: a ready-made text (the area of a clinic, or the
/// mock's line), or built from the pieces the API gives.
String? _subtitle(BuildContext context, SearchResult r) {
  if (r.subtitle != null) return r.subtitle;
  final copy = context.l10n;
  if (r.branchCount > 1) {
    return copy.searchInBranches(context.digits(r.branchCount));
  }
  final parts = [
    if (r.type == SearchResultType.doctor && r.departmentName != null)
      r.departmentName!,
    if (r.type == SearchResultType.specialty) copy.searchAllDoctors,
    if (r.type == SearchResultType.service && r.departmentName != null)
      copy.searchUnder(r.departmentName!),
    if (r.type != SearchResultType.clinic && r.clinicLabel != null)
      r.clinicLabel!,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

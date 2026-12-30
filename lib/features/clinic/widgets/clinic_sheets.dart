import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/insurance_company.dart';
import '../../../core/l10n/l10n.dart';

/// D2-Hours
Future<void> showHoursSheet(BuildContext context, Clinic clinic) {
  return showAppSheet<void>(
    context,
    title: context.l10n.clinicHoursTitle,
    builder: (_) => SingleChildScrollView(
      child: AppKeyValue([
        for (final d in clinic.workingHours)
          (
            d.day,
            Text(
              d.isClosed ? context.l10n.clinicClosed : d.periods.join('\n'),
              style: AppText.body.copyWith(
                fontWeight: d.isClosed ? FontWeight.w500 : FontWeight.w600,
                color: d.isClosed ? AppColors.red : AppColors.ink,
              ),
            ),
          ),
      ]),
    ),
  );
}

/// D3-Address: "المنطقة، العنوان" and the Google Maps button. [area] is the
/// area name; null shows the address alone.
Future<void> showAddressSheet(
  BuildContext context,
  Clinic clinic, {
  String? area,
}) {
  return showAppSheet<void>(
    context,
    title: context.l10n.commonAddress,
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: AppIcon(AppIcons.pin, color: AppColors.blue),
            ),
            Expanded(
              child: Text(
                [
                  ?area,
                  if (clinic.address != null) clinic.address!,
                ].join(context.isArabic ? '، ' : ', '),
                style: AppText.body.copyWith(fontSize: 15, height: 1.7),
              ),
            ),
          ],
        ),
        _MapsButton(
          label: context.l10n.clinicGoogleMaps,
          onTap: clinic.mapsUrl == null
              ? null
              : () => ExternalLauncher.maps(clinic.mapsUrl!),
        ),
      ],
    ),
  );
}

/// D4-Insurance
Future<void> showInsuranceSheet(
  BuildContext context,
  List<InsuranceCompany> insurers,
) {
  return showAppSheet<void>(
    context,
    title: context.l10n.clinicInsurersTitle,
    builder: (_) => SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Column(
            children: [
              for (final (i, company) in insurers.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
                  decoration: i == 0
                      ? null
                      : const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: AppColors.divider),
                          ),
                        ),
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Semantics(
                        image: true,
                        label: context.l10n.clinicInsurerLogo(company.name),
                        child: Container(
                          width: 52,
                          height: 52,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.page,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          // No logo yet = the plain placeholder box.
                          child: company.logoUrl == null
                              ? null
                              : Image.network(
                                  company.logoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Text(company.name, style: AppText.bodyStrong),
                      ),
                      const AppIcon(
                        AppIcons.check,
                        strokeWidth: 2.4,
                        color: AppColors.green,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Text(context.l10n.clinicCoverageNote, style: AppText.caption),
        ],
      ),
    ),
  );
}

/// "موقع خرائط جوجل" (`.gmaps`): 56 high, soft blue, with an external-link
/// icon at the end.
class _MapsButton extends StatelessWidget {
  const _MapsButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        color: AppColors.insSoft,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: const BorderSide(color: AppColors.blue, width: 1.5),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                const AppIcon(AppIcons.map, size: 22, color: AppColors.blue),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.label.copyWith(
                      fontSize: 15.5,
                      color: AppColors.blue,
                    ),
                  ),
                ),
                const AppIcon(
                  AppIcons.external,
                  size: 18,
                  color: AppColors.blue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

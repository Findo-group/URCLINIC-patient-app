import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/home_feed.dart';
import '../../../core/l10n/appointment_patient_text.dart';
import '../../../core/l10n/l10n.dart';

/// "موعدك الجاي" card (`.up-next`).
class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({super.key, required this.appointment, this.onTap});

  final Appointment appointment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final r = BorderRadius.circular(AppRadius.xl);
    final whoStyle = AppText.body.copyWith(
      fontSize: 13.5,
      color: AppColors.inkSoft,
    );
    return Material(
      color: AppColors.sky,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.homeNextAppointment,
                      style: AppText.body.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blueInk,
                      ),
                    ),
                  ),
                  const AppIcon(
                    AppIcons.chevron,
                    size: 18,
                    color: AppColors.navy,
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.s10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Text(
                    ArDate.weekdayDayMonth(
                      a.dateTime,
                      lang: context.languageCode,
                    ),
                    style: AppText.title.copyWith(height: 1.3),
                  ),
                  Text(
                    ArDate.time(a.dateTime, lang: context.languageCode),
                    style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  if (a.doctorName != null)
                    Text(a.doctorName!, style: whoStyle),
                  Text(a.clinicLabel, style: whoStyle),
                  if (a.dependantName != null)
                    Text(
                      context.l10n.widgetPatientLine(
                        a.dependantLabel(context.l10n)!,
                      ),
                      style: whoStyle.copyWith(
                        color: AppColors.dependant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ad banner (`.bnr`): the advert image, or a soft placeholder, with the
/// "إعلان" tag. [width] follows the screen (88% of it).
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({
    super.key,
    required this.banner,
    required this.width,
    this.onTap,
  });

  final HomeBanner banner;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.banner);
    final hasText = banner.text != null && banner.imageUrl == null;
    return Semantics(
      label: banner.clinicLabel.isEmpty ? null : banner.clinicLabel,
      button: true,
      child: ClipRRect(
        borderRadius: r,
        child: SizedBox(
          width: width,
          height: AppSizes.bannerH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-0.87, -0.5),
                    end: const Alignment(0.87, 0.5),
                    colors: [
                      hasText ? AppColors.heroBottom : AppColors.bannerFrom,
                      hasText ? AppColors.blueDeep : AppColors.bannerTo,
                    ],
                  ),
                ),
              ),
              if (banner.imageUrl != null)
                Image.network(
                  banner.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _BannerPlaceholder(),
                )
              else if (!hasText)
                const _BannerPlaceholder(),
              if (hasText) _BannerText(banner: banner) else const _AdBadge(),
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerPlaceholder extends StatelessWidget {
  const _BannerPlaceholder();

  @override
  Widget build(BuildContext context) => const Center(
    child: AppIcon(
      AppIcons.tooth,
      size: 44,
      strokeWidth: 1.4,
      color: AppColors.placeholder,
    ),
  );
}

/// "إعلان" tag over an image (`.bnr.ph2>.adtag`).
class _AdBadge extends StatelessWidget {
  const _AdBadge();

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: AppSpacing.s10,
    end: AppSpacing.s10,
    child: _AdTag(background: AppColors.adDark),
  );
}

class _AdTag extends StatelessWidget {
  const _AdTag({required this.background});

  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      context.l10n.homeAd,
      style: AppText.caption.copyWith(
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: AppColors.onColor,
      ),
    ),
  );
}

/// Text advert without an image (`.bnrov`): dark fade, tag, name, line.
class _BannerText extends StatelessWidget {
  const _BannerText({required this.banner});

  final HomeBanner banner;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional(0.56, 0),
          colors: [AppColors.scrim, AppColors.scrimClear],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: [
            const _AdTag(background: AppColors.adGlass),
            Text(
              banner.clinicLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyStrong.copyWith(
                fontSize: 17,
                color: AppColors.onColor,
              ),
            ),
            Text(
              banner.text!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: AppColors.onColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page dots under the banners (`.dots`).
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    this.onImage = false,
  });

  final int count;
  final int index;

  /// White dots over a photo (`.gdots`), instead of blue ones.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == index ? (onImage ? 16 : 18) : 6,
            height: 6,
            decoration: BoxDecoration(
              color: onImage
                  ? (i == index
                        ? AppColors.onColor
                        : AppColors.onColor.withValues(alpha: 0.6))
                  : (i == index ? AppColors.blueDeep : AppColors.grab),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
      ],
    );
  }
}

/// Floating "اسأل" button (`.up-ask`). No action in the demo.
class AskButton extends StatelessWidget {
  const AskButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: [
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 20,
            spreadRadius: -6,
            color: AppColors.askShadow,
          ),
        ],
      ),
      child: Material(
        color: AppColors.blueDeep,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap ?? () {},
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s6,
              children: [
                const AppIcon(
                  AppIcons.chat,
                  size: 18,
                  color: AppColors.onColor,
                ),
                Text(
                  context.l10n.homeAsk,
                  style: AppText.body.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

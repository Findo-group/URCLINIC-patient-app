import 'package:flutter/material.dart';

import '../../../data/models/offer.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../../utils/ar_date.dart';
import '../../utils/arabic_digits.dart';
import '../../l10n/l10n.dart';

/// How the date line under an offer is written in the demo.
enum OfferDateStyle {
  /// "لين ١٠ ديسمبر" on its own line (B1 strip).
  until,

  /// "`clinic` · لين ١٠ ديسمبر" (B4 list).
  clinicAndUntil,

  /// "من ١ ديسمبر إلى ١٠ ديسمبر · للحجز من التطبيق" (D1), no clinic line.
  range,
}

/// Coupon-style offer card (`.up-coupon`): orange % stub + text.
class OfferCoupon extends StatelessWidget {
  const OfferCoupon({
    super.key,
    required this.offer,
    this.dateStyle = OfferDateStyle.until,
    this.width = 248,
    this.compact = false,
    this.flat = false,
    this.onTap,
  });

  final Offer offer;
  final OfferDateStyle dateStyle;

  /// Null = full width.
  final double? width;

  /// The home strip ticket (`.offer.tk`): 178x56, smaller type.
  final bool compact;

  /// The offer inside a clinic page (`.offer.inclinic`): radius 12, no notches.
  final bool flat;
  final VoidCallback? onTap;

  double get _stub => compact ? 54 : (flat ? 56 : 68);
  double get _radius =>
      compact ? AppRadius.sm : (flat ? AppRadius.field : AppRadius.md);

  List<String> _lines(BuildContext context) {
    final until = context.l10n.widgetUntil(
      ArDate.dayMonth(offer.endDate, lang: context.languageCode),
    );
    return switch (dateStyle) {
      OfferDateStyle.until => [offer.clinicLabel, until],
      OfferDateStyle.clinicAndUntil => ['${offer.clinicLabel} · $until'],
      OfferDateStyle.range => [
        context.l10n.widgetRange(
          ArDate.dayMonth(
            offer.startDate ?? offer.endDate,
            lang: context.languageCode,
          ),
          ArDate.dayMonth(offer.endDate, lang: context.languageCode),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(_radius);
    final card = Material(
      color: AppColors.card,
      borderRadius: r,
      shadowColor: AppColors.heroShadow,
      elevation: compact ? 0.5 : 0,
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () {},
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: compact ? 56 : (flat ? 0 : 76),
            maxHeight: compact ? 56 : double.infinity,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _percentStub(
                  context,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
                Expanded(
                  child: Padding(
                    padding: compact
                        ? const EdgeInsetsDirectional.only(
                            start: AppSpacing.s10,
                            end: AppSpacing.s8,
                          )
                        : EdgeInsets.symmetric(
                            horizontal: flat ? AppSpacing.s10 : AppSpacing.s12,
                            vertical: flat ? 7 : AppSpacing.s10,
                          ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s2,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body.copyWith(
                            fontSize: (compact || flat) ? 13.5 : null,
                            fontWeight: FontWeight.w600,
                            height: compact ? 1.35 : 1.45,
                          ),
                        ),
                        for (final line in _lines(context))
                          Text(
                            line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              fontSize: compact ? 10.5 : 11.5,
                              height: compact ? 1.35 : null,
                              color: compact ? AppColors.ticketSub : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Notches cut into the card on the dashed line (`::before/::after`).
    final notched = Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        for (final top in flat ? const <bool>[] : [true, false])
          PositionedDirectional(
            start: compact ? 48 : _stub - 7,
            top: top ? (compact ? -6 : -7) : null,
            bottom: top ? null : (compact ? -6 : -7),
            child: Container(
              width: compact ? 12 : 14,
              height: compact ? 12 : 14,
              decoration: const BoxDecoration(
                color: AppColors.page,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
    return width == null ? notched : SizedBox(width: width, child: notched);
  }

  /// "٢٠٪" for a percent, "٧٫٥" for dinars.
  String _number(BuildContext context) {
    final label = offer.discountLabel;
    final shown = context.isArabic
        ? label.replaceAll('.', '٫').arDigits
        : label;
    return offer.isAmount ? shown : context.l10n.widgetPercent(shown);
  }

  Widget _percentStub(BuildContext context, {required bool rtl}) {
    return Container(
      width: _stub,
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadiusDirectional.horizontal(
          start: Radius.circular(_radius),
        ),
      ),
      child: CustomPaint(
        painter: _DashedEndLine(rtl: rtl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _number(context),
              style: AppText.title.copyWith(
                fontSize: compact ? 17 : (flat ? 15 : 20),
                fontWeight: (compact || flat) ? FontWeight.w600 : null,
                color: AppColors.orange,
                height: 1.15,
              ),
            ),
            Text(
              offer.isAmount
                  ? context.l10n.widgetAmountDiscount
                  : context.l10n.widgetDiscount,
              style: AppText.caption.copyWith(
                fontSize: compact ? 10 : 11.5,
                fontWeight: compact ? FontWeight.w400 : FontWeight.w600,
                color: AppColors.orange,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical dashed line on the stub's end edge
/// (left in RTL, right in LTR).
class _DashedEndLine extends CustomPainter {
  const _DashedEndLine({required this.rtl});

  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.orangeLine
      ..strokeWidth = 1.5;
    final x = rtl ? 0.75 : size.width - 0.75;
    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedEndLine old) => old.rtl != rtl;
}

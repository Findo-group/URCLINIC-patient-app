import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/cards/offer_coupon.dart';
import '../../../core/widgets/snap_physics.dart';
import '../../../data/models/offer.dart';
import '../../home/widgets/home_widgets.dart';
import '../../offers/widgets/offer_sheet.dart';

/// "العروض" of the open branch: the title with "عرض الكل (n)", then the
/// offers. One offer fills the width; several are 82% wide, so the next one
/// peeks in, with page dots (`.ocar`, `.odots`).
class ClinicOffers extends StatefulWidget {
  const ClinicOffers({
    super.key,
    required this.offers,
    required this.total,
    required this.onSeeAll,
  });

  final List<Offer> offers;

  /// Shown in "عرض الكل (n)"; the link appears when it is more than one.
  final int total;
  final VoidCallback onSeeAll;

  @override
  State<ClinicOffers> createState() => _ClinicOffersState();
}

class _ClinicOffersState extends State<ClinicOffers> {
  final _controller = ScrollController();
  int _index = 0;
  double _step = 1;

  static const _gap = 10.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final i = (_controller.offset / _step).round().clamp(
        0,
        widget.offers.length - 1,
      );
      if (i != _index) setState(() => _index = i);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _coupon(Offer o) => OfferCoupon(
    offer: o,
    width: null,
    flat: true,
    dateStyle: OfferDateStyle.range,
    onTap: () => openOffer(context, o),
  );

  @override
  Widget build(BuildContext context) {
    final offers = widget.offers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: Text(context.l10n.commonOffers, style: AppText.h2),
              ),
              if (widget.total > 1)
                AppLink(
                  context.l10n.clinicSeeAllCount(context.digits(widget.total)),
                  bold: true,
                  onTap: widget.onSeeAll,
                ),
            ],
          ),
        ),
        if (offers.length == 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: _coupon(offers.single),
          )
        else ...[
          LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - 2 * AppSpacing.s16) * 0.82;
              _step = width + _gap;
              return SingleChildScrollView(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                physics: SnapPhysics(_step),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _gap,
                    children: [
                      for (final o in offers)
                        SizedBox(width: width, child: _coupon(o)),
                    ],
                  ),
                ),
              );
            },
          ),
          PageDots(count: offers.length, index: _index),
        ],
      ],
    );
  }
}

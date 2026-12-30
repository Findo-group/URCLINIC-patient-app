import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';
import '../widgets/booking_success_card.dart';

/// E5-Success: the blue check, "تم حجز الموعد بنجاح" and the booking rows.
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({
    super.key,
    required this.draft,
    required this.number,
  });

  final BookingDraft draft;
  final int number;

  @override
  Widget build(BuildContext context) {
    final name = draft.dependant?.displayName ?? draft.patientName;
    return Scaffold(
      bottomNavigationBar: AppBottomBar(
        child: AppButton(
          context.l10n.bookingGoToAppointments,
          variant: AppButtonVariant.navy,
          onPressed: () => context.go(AppRoutes.appointments),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            46,
            AppSpacing.s16,
            AppSpacing.s24,
          ),
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s10,
                children: [
                  const Align(child: AppCheckBadge()),
                  Text(
                    context.l10n.bookingSuccess,
                    textAlign: TextAlign.center,
                    style: AppText.title.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    context.l10n.bookingConfirmedFor(name),
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(
                      fontSize: 16,
                      color: AppColors.ink,
                    ),
                  ),
                  const AppDashedLine(),
                  BookingSuccessRows(draft: draft, number: number),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

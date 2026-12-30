import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';

/// G2 confirm dialog body (`O.cancelAsk`). Pops `null` when dismissed, `true`
/// when cancelled and `false` when the request failed.
class CancelConfirmBody extends StatefulWidget {
  const CancelConfirmBody({
    super.key,
    required this.number,
    required this.onConfirm,
  });

  final int number;

  /// Runs while the dialog stays open with its button loading.
  final Future<bool> Function() onConfirm;

  @override
  State<CancelConfirmBody> createState() => _CancelConfirmBodyState();
}

class _CancelConfirmBodyState extends State<CancelConfirmBody> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final done = await widget.onConfirm();
    if (mounted) Navigator.pop(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return PopScope(
      canPop: !_busy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          const Align(
            child: _RoundIcon(
              AppIcons.calendar,
              size: 64,
              iconSize: 28,
              background: AppColors.redCircle,
              color: AppColors.red,
            ),
          ),
          Text(
            copy.appointmentsConfirmCancel,
            textAlign: TextAlign.center,
            style: _title,
          ),
          Text(
            copy.commonApptHash(context.digits(widget.number)),
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.muted),
          ),
          AppButton(
            copy.appointmentsCancelAppointment,
            variant: AppButtonVariant.red,
            loading: _busy,
            onPressed: _confirm,
          ),
          Align(
            child: AppLink(
              copy.commonBack,
              fontSize: 14,
              muted: true,
              onTap: _busy ? null : () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// `O.cancelDone`: blue check and "تم إلغاء الموعد"; closes by itself.
class CancelDoneBody extends StatefulWidget {
  const CancelDoneBody({super.key});

  /// How long it stays (the demo moves on after 1.6 seconds).
  static const duration = Duration(milliseconds: 1600);

  @override
  State<CancelDoneBody> createState() => _CancelDoneBodyState();
}

class _CancelDoneBodyState extends State<CancelDoneBody> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(CancelDoneBody.duration, () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s10,
      children: [
        const _RoundIcon(
          AppIcons.check,
          size: 84,
          iconSize: 34,
          background: AppColors.blue,
          color: AppColors.onColor,
        ),
        Text(
          context.l10n.appointmentsCancelledDone,
          textAlign: TextAlign.center,
          style: _title,
        ),
      ],
    ),
  );
}

final _title = AppText.title.copyWith(
  fontSize: 19,
  fontWeight: FontWeight.w600,
);

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(
    this.icon, {
    required this.size,
    required this.iconSize,
    required this.background,
    required this.color,
  });

  final String icon;
  final double size;
  final double iconSize;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: AppIcon(icon, size: iconSize, color: color),
  );
}

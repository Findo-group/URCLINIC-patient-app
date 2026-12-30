import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';

/// "أضف التاريخ الطبي" textarea (`.ta`): 110 high with the "٠/٢٥٠" counter
/// inside, at its bottom end.
class HistoryField extends StatefulWidget {
  const HistoryField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<HistoryField> createState() => _HistoryFieldState();
}

class _HistoryFieldState extends State<HistoryField> {
  late final _controller = TextEditingController(text: widget.value);

  static const _max = 250;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Text(context.l10n.bookingAddHistory, style: AppText.h2),
        SizedBox(
          height: 110,
          child: Stack(
            children: [
              TextField(
                controller: _controller,
                maxLength: _max,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: AppText.body,
                onChanged: widget.onChanged,
                decoration: InputDecoration(
                  hintText: context.l10n.bookingAddHistory,
                  counterText: '',
                  contentPadding: const EdgeInsets.fromLTRB(14, 12, 14, 26),
                ),
              ),
              PositionedDirectional(
                bottom: AppSpacing.s8,
                end: AppSpacing.s12,
                child: IgnorePointer(
                  child: Text(
                    context.slashCounter(widget.value.length, _max),
                    style: AppText.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.hint,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

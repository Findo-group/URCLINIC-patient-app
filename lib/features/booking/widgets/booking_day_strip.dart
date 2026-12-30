import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../cubit/booking_calendar.dart';

/// Days strip (`.days` / `.day`) in a white card: 58x76 tiles with the month,
/// the day number and the weekday. Selected = soft blue, leave = grey with
/// "إجازة". It starts on a Friday and scrolls through the whole booking
/// window.
class BookingDayStrip extends StatefulWidget {
  const BookingDayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<BookingDay> days;
  final BookingDay? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  State<BookingDayStrip> createState() => _BookingDayStripState();
}

class _BookingDayStripState extends State<BookingDayStrip> {
  static const _tile = 58.0;
  static const _gap = 4.0;
  static const _extent = _tile + _gap;

  final _controller = ScrollController();

  @override
  void didUpdateWidget(BookingDayStrip old) {
    super.didUpdateWidget(old);
    // The form opens on its first bookable day: bring it into view.
    if (old.selected == null && widget.selected != null) _reveal();
  }

  void _reveal() {
    final index = widget.days.indexWhere(
      (d) => d.date == widget.selected!.date,
    );
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      _controller.jumpTo(
        (index * _extent).clamp(0, _controller.position.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: SizedBox(
        height: 76,
        child: ListView.separated(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemCount: widget.days.length,
          separatorBuilder: (_, _) => const SizedBox(width: _gap),
          itemBuilder: (context, i) {
            final d = widget.days[i];
            return _DayTile(
              day: d,
              selected: d.date == widget.selected?.date,
              onTap: d.isSelectable ? () => widget.onSelect(d.date) : null,
            );
          },
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final BookingDay day;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.languageCode;
    final leave = day.status == BookingDayStatus.leave;
    final grey = day.status != BookingDayStatus.open;
    final r = BorderRadius.circular(AppRadius.field);
    final bg = grey
        ? AppColors.leave
        : selected
        ? AppColors.daySelected
        : AppColors.card;
    final small = AppText.caption.copyWith(fontSize: 11.5, height: 1.2);
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      button: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          // A selected leave day keeps its grey with a ring.
          side: grey && selected
              ? const BorderSide(color: AppColors.checkLine, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: SizedBox(
            width: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  ArDate.month(day.date, lang: lang),
                  style: small.copyWith(
                    color: grey
                        ? AppColors.onDisabled
                        : (selected ? AppColors.blue : AppColors.muted),
                  ),
                ),
                Text(
                  context.digits(day.date.day),
                  style: AppText.title.copyWith(
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: grey ? AppColors.onDisabled : AppColors.navy,
                  ),
                ),
                Text(
                  leave
                      ? context.l10n.bookingLeaveLabel
                      : ArDate.weekday(day.date, lang: lang),
                  style: small.copyWith(
                    color: grey ? AppColors.onDisabled : AppColors.muted,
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

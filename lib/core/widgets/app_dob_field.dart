import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import '../utils/ar_date.dart';
import 'app_field.dart';
import 'app_icon.dart';

/// Birth date as three selects (`.dob`): day, month, year. [onChanged] is
/// called once all three are chosen; the day is kept inside the month and the
/// date is never in the future.
class AppDobField extends StatefulWidget {
  const AppDobField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  @override
  State<AppDobField> createState() => _AppDobFieldState();
}

class _AppDobFieldState extends State<AppDobField> {
  late int? _day = widget.value?.day;
  late int? _month = widget.value?.month;
  late int? _year = widget.value?.year;

  /// Days of the chosen month (29 February stays possible until a year is
  /// chosen).
  int get _daysInMonth =>
      _month == null ? 31 : DateTime(_year ?? 2000, _month! + 1, 0).day;

  void _set({int? day, int? month, int? year}) {
    setState(() {
      _day = day ?? _day;
      _month = month ?? _month;
      _year = year ?? _year;
      if (_day != null && _day! > _daysInMonth) _day = _daysInMonth;
    });
    if (_day == null || _month == null || _year == null) return;

    var date = DateTime(_year!, _month!, _day!);
    final today = DateUtils.dateOnly(DateTime.now());
    if (date.isAfter(today)) {
      date = today;
      setState(() {
        _day = today.day;
        _month = today.month;
      });
    }
    widget.onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final thisYear = DateTime.now().year;
    final row = Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: _DobSelect(
            hint: copy.commonDay,
            value: _day,
            items: {
              for (var d = 1; d <= _daysInMonth; d++) d: context.digits(d),
            },
            onChanged: (d) => _set(day: d),
            error: widget.errorText != null,
          ),
        ),
        Expanded(
          child: _DobSelect(
            hint: copy.commonMonth,
            value: _month,
            items: {
              for (var m = 1; m <= 12; m++)
                m: ArDate.month(DateTime(2000, m), lang: context.languageCode),
            },
            onChanged: (m) => _set(month: m),
            error: widget.errorText != null,
          ),
        ),
        Expanded(
          child: _DobSelect(
            hint: copy.commonYear,
            value: _year,
            items: {
              for (var y = thisYear; y >= thisYear - 100; y--)
                y: context.digits(y),
            },
            onChanged: (y) => _set(year: y),
            error: widget.errorText != null,
          ),
        ),
      ],
    );
    if (widget.errorText == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [row, AppErrorText(widget.errorText!)],
    );
  }
}

/// `.sel`
class _DobSelect extends StatelessWidget {
  const _DobSelect({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.error,
  });

  final String hint;
  final int? value;
  final Map<int, String> items;
  final ValueChanged<int?> onChanged;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.selectH,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
      decoration: BoxDecoration(
        color: error ? AppColors.fieldError : AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(
          color: error ? AppColors.fieldErrorLine : AppColors.fieldLine,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 320,
          borderRadius: BorderRadius.circular(AppRadius.field),
          dropdownColor: AppColors.card,
          style: AppText.body,
          hint: Text(hint, style: AppText.body.copyWith(color: AppColors.hint)),
          icon: const AppIcon(
            AppIcons.chevronDown,
            size: 16,
            color: AppColors.hint,
          ),
          items: [
            for (final entry in items.entries)
              DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_overlays.dart';
import '../cubit/appointment_filter.dart';

/// Opens the G1 filter sheet (`O.apfilter`). Returns the filter to apply, or
/// null when it was dismissed.
Future<AppointmentFilter?> showAppointmentsFilterSheet(
  BuildContext context, {
  required AppointmentFilter initial,
  required AppointmentFilterOptions options,
  required int Function(AppointmentFilter) countFor,
}) {
  final key = GlobalKey<_FilterBodyState>();
  return showAppSheet<AppointmentFilter>(
    context,
    title: context.l10n.commonFilter,
    trailing: (_) => AppLink(
      context.l10n.homeClear,
      bold: true,
      fontSize: 15,
      onTap: () => key.currentState?.clear(),
    ),
    builder: (_) => _FilterBody(
      key: key,
      initial: initial,
      options: options,
      countFor: countFor,
    ),
  );
}

class _FilterBody extends StatefulWidget {
  const _FilterBody({
    super.key,
    required this.initial,
    required this.options,
    required this.countFor,
  });

  final AppointmentFilter initial;
  final AppointmentFilterOptions options;
  final int Function(AppointmentFilter) countFor;

  @override
  State<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends State<_FilterBody> {
  late AppointmentFilter _draft = widget.initial;

  void clear() => setState(() => _draft = const AppointmentFilter());

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final o = widget.options;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: [
                _Section(
                  title: copy.commonPatient,
                  selected: _draft.patient,
                  onPick: (v) => setState(() => _draft = _draft.withPatient(v)),
                  choices: [
                    if (o.hasMe) (AppointmentFilter.me, copy.bookingMe, null),
                    for (final name in o.dependants) (name, name, null),
                  ],
                ),
                _Section(
                  title: copy.commonDoctor,
                  selected: _draft.doctor,
                  onPick: (v) => setState(() => _draft = _draft.withDoctor(v)),
                  choices: [
                    for (final d in o.doctors) (d.name, d.name, d.clinic),
                  ],
                ),
                _Section(
                  title: copy.commonClinic,
                  selected: _draft.clinic,
                  onPick: (v) => setState(() => _draft = _draft.withClinic(v)),
                  choices: [for (final c in o.clinics) (c, c, null)],
                ),
              ],
            ),
          ),
        ),
        AppButton(
          copy.homeShowResults(context.digits(widget.countFor(_draft))),
          onPressed: () => Navigator.pop(context, _draft),
        ),
      ],
    );
  }
}

/// A titled group of radio choices; "الكل" (null) always comes first.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.selected,
    required this.onPick,
    required this.choices,
  });

  final String title;
  final String? selected;
  final ValueChanged<String?> onPick;

  /// (value, title, subtitle)
  final List<(String, String, String?)> choices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s4),
          child: Text(
            title,
            style: AppText.label.copyWith(
              fontSize: 13,
              color: AppColors.sectionInk,
            ),
          ),
        ),
        _Choice(
          title: context.l10n.homeAll,
          on: selected == null,
          onTap: () => onPick(null),
        ),
        for (final (value, label, subtitle) in choices)
          _Choice(
            title: label,
            subtitle: subtitle,
            on: selected == value,
            onTap: () => onPick(value),
          ),
      ],
    );
  }
}

/// `.hfopt`: white row with a thin outline, blue when chosen.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.on,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: on ? AppColors.blue : AppColors.softLine),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle != null)
                        Text(subtitle!, style: AppText.caption),
                    ],
                  ),
                ),
                AppRadio(selected: on),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

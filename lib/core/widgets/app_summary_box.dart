import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import 'app_surfaces.dart';

/// Grey box of summary rows inside a dialog (`.sumbox`). Put a [SummaryRule]
/// between two groups of rows.
class SummaryBox extends StatelessWidget {
  const SummaryBox({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s14,
      vertical: AppSpacing.s6,
    ),
    decoration: BoxDecoration(
      color: AppColors.sumBox,
      borderRadius: BorderRadius.circular(AppRadius.field),
    ),
    child: Column(children: children),
  );
}

/// `.sumbox .kv`: a 70 wide muted label and a semi-bold value.
class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value, {super.key, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => _RowLayout(
    label: label,
    value: Text(value, style: _valueStyle(valueColor)),
  );
}

/// A [SummaryRow] kept on one line. A longer value gets a small arrow at the
/// end of the row, and a tap shows all of it.
class ExpandableSummaryRow extends StatefulWidget {
  const ExpandableSummaryRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  State<ExpandableSummaryRow> createState() => _ExpandableSummaryRowState();
}

class _ExpandableSummaryRowState extends State<ExpandableSummaryRow> {
  bool _open = false;

  bool _fits(BuildContext context, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.value,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final style = _valueStyle(null);
    return _RowLayout(
      label: widget.label,
      value: LayoutBuilder(
        builder: (context, box) {
          if (_fits(context, style, box.maxWidth)) {
            return Text(widget.value, style: style);
          }
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s6,
              children: [
                Expanded(
                  child: Text(
                    widget.value,
                    style: style,
                    maxLines: _open ? null : 1,
                    overflow: _open ? null : TextOverflow.ellipsis,
                  ),
                ),
                AppIcon(
                  _open ? AppIcons.chevronUp : AppIcons.chevronDown,
                  size: 18,
                  color: AppColors.muted,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

TextStyle _valueStyle(Color? color) =>
    AppText.bodyStrong.copyWith(fontSize: 14, color: color ?? AppColors.ink);

class _RowLayout extends StatelessWidget {
  const _RowLayout({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s10,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: AppText.body.copyWith(color: AppColors.muted),
          ),
        ),
        Expanded(child: value),
      ],
    ),
  );
}

/// Dashed line between two groups of [SummaryRow]s (`.dashline`).
class SummaryRule extends StatelessWidget {
  const SummaryRule({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.s2),
    child: AppDashedLine(),
  );
}

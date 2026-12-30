import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_surfaces.dart';

/// White card of label / value cells in two columns (`.grid2`).
class DetailsGrid extends StatelessWidget {
  const DetailsGrid({super.key, required this.cells, this.title});

  final List<DetailsCell> cells;

  /// Heading above the grid (e.g. "تفاصيل الموعد").
  final String? title;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          if (title != null)
            Text(
              title!,
              style: AppText.h2.copyWith(fontSize: 18, color: AppColors.ink),
            ),
          for (var i = 0; i < cells.length; i += 2)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                Expanded(child: cells[i]),
                Expanded(
                  child: i + 1 < cells.length ? cells[i + 1] : const SizedBox(),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// One label and value with a thin line under it.
class DetailsCell extends StatelessWidget {
  const DetailsCell(this.label, this.value, {super.key, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: AppSpacing.s10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.divider)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s2,
      children: [
        Text(label, style: AppText.caption.copyWith(fontSize: 11.5)),
        Text(
          value,
          style: AppText.bodyStrong.copyWith(
            fontSize: 13.5,
            color: color ?? AppColors.ink,
          ),
        ),
      ],
    ),
  );
}

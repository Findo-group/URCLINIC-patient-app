import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_controls.dart';
import 'app_overlays.dart';

/// Opens a sort sheet (`O.sort`, `O.osort`): one radio row per option.
/// Returns the picked value, or null when it was dismissed.
Future<T?> showAppSortSheet<T>(
  BuildContext context, {
  required String title,
  required T selected,
  required List<(T, String)> options,
}) {
  return showAppSheet<T>(
    context,
    title: title,
    showClose: false,
    builder: (sheet) => SingleChildScrollView(
      child: Column(
        children: [
          for (var i = 0; i < options.length; i++)
            _SortRow(
              label: options[i].$2,
              selected: options[i].$1 == selected,
              last: i == options.length - 1,
              onTap: () => Navigator.pop(sheet, options[i].$1),
            ),
        ],
      ),
    ),
  );
}

/// `.frow`: text and a radio, with a thin line under it.
class _SortRow extends StatelessWidget {
  const _SortRow({
    required this.label,
    required this.selected,
    required this.last,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    inMutuallyExclusiveGroup: true,
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            Expanded(
              child: Text(label, style: AppText.body.copyWith(fontSize: 14.5)),
            ),
            AppRadio(selected: selected),
          ],
        ),
      ),
    ),
  );
}

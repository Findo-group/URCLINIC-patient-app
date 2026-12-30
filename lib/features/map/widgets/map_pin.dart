import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_icon.dart';

/// Map pin (`.mpin`): a drop with a tooth. The tip is at the bottom centre,
/// so the marker is placed with `Alignment.topCenter`.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// The size of the hit area the marker reserves.
  static const box = 44.0;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 42.0 : 34.0;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: box,
          height: box,
          child: OverflowBox(
            maxWidth: 60,
            maxHeight: 60,
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : AppColors.blue,
                  border: Border.all(color: AppColors.card, width: 2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size / 2),
                    topRight: Radius.circular(size / 2),
                    bottomRight: Radius.circular(size / 2),
                  ),
                  boxShadow: AppShadows.float,
                ),
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: const AppIcon(
                    AppIcons.tooth,
                    size: 17,
                    color: AppColors.onColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

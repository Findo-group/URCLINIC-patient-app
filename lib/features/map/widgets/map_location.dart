import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_icon.dart';

/// `.locbtn`: the "موقعي" button over the map.
class MapLocateButton extends StatelessWidget {
  const MapLocateButton({super.key, required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  static const size = 50.0;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return Semantics(
      button: true,
      label: context.l10n.mapMyLocation,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: r, boxShadow: AppShadows.float),
        child: Material(
          color: AppColors.card,
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: busy ? null : onTap,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: busy
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const AppIcon(
                        AppIcons.locate,
                        size: 24,
                        color: AppColors.blue,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The device's own dot on the map.
class MapMeDot extends StatelessWidget {
  const MapMeDot({super.key});

  static const size = 18.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.blue,
      border: Border.all(color: AppColors.card, width: 3),
      boxShadow: AppShadows.float,
    ),
  );
}

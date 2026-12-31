import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';

/// Over the map (`.maptop`): the back button.
class MapTopBar extends StatelessWidget {
  const MapTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppShadows.float,
        ),
        child: AppIconButton(
          icon: AppIcons.back,
          semanticLabel: context.l10n.commonBack,
          background: AppColors.card,
          size: 46,
          onTap: () => context.pop(),
        ),
      ),
    );
  }
}

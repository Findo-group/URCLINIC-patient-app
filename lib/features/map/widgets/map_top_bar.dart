import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';

/// Over the map (`.maptop`): the back button and a search bar that opens the
/// search page.
class MapTopBar extends StatelessWidget {
  const MapTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return Row(
      spacing: AppSpacing.s10,
      children: [
        DecoratedBox(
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
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              boxShadow: AppShadows.float,
            ),
            child: Material(
              color: AppColors.card,
              borderRadius: r,
              child: InkWell(
                borderRadius: r,
                onTap: () => context.push(AppRoutes.search),
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  child: Row(
                    spacing: AppSpacing.s10,
                    children: [
                      const AppIcon(AppIcons.search, color: AppColors.blue),
                      Expanded(
                        child: Text(
                          context.l10n.mapSearchHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.input.copyWith(
                            color: AppColors.searchHint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

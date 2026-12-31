import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/home_cubit.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_icon.dart';

/// Blue top of the home (`.hhero`): greeting, map and notification buttons,
/// and the search bar. Its bottom edge is an ellipse, like the demo.
class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.greeting,
    required this.name,
    required this.unread,
  });

  final String greeting;
  final String name;
  final bool unread;

  /// Depth of the curved bottom edge.
  static const _curve = 37.0;

  /// The blue background reaches 40 past each side so the curve is wide.
  static const _bleed = 40.0;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          Positioned.fill(
            left: -_bleed,
            right: -_bleed,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.elliptical(width / 2 + _bleed, _curve),
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.34, -1),
                    end: Alignment(0.34, 1),
                    stops: [0, 0.45, 1],
                    colors: [
                      AppColors.heroTop,
                      AppColors.blueDeep,
                      AppColors.heroBottom,
                    ],
                  ),
                ),
                child: CustomPaint(painter: _HeroRings()),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              top + AppSpacing.s14,
              AppSpacing.s20,
              17,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s11,
              children: [
                Row(
                  spacing: AppSpacing.s10,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            greeting,
                            style: AppText.body.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.onColor.withValues(alpha: 0.78),
                            ),
                          ),
                          Text(
                            copy.homeHello(name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.title.copyWith(
                              fontSize: 21.5,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                              color: AppColors.onColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppGlassButton(
                      icon: AppIcons.map,
                      label: copy.commonMap,
                      onTap: () => context.push(AppRoutes.map),
                    ),
                    AppGlassButton(
                      icon: AppIcons.bellHome,
                      label: unread
                          ? copy.homeNotificationsNew
                          : copy.commonNotifications,
                      badge: unread,
                      onTap: () async {
                        final home = context.read<HomeCubit>();
                        await context.push(AppRoutes.notifications);
                        await home.refreshUnread();
                      },
                    ),
                  ],
                ),
                _HeroSearch(
                  placeholder: copy.commonSearchHint,
                  label: copy.widgetSearch,
                  onTap: () => context.push(AppRoutes.search),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White search bar (`.hsearch`): hint text and a soft icon tile.
class _HeroSearch extends StatelessWidget {
  const _HeroSearch({
    required this.placeholder,
    required this.label,
    required this.onTap,
  });

  final String placeholder;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    return Semantics(
      button: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 10),
              blurRadius: 24,
              spreadRadius: -8,
              color: AppColors.heroShadow,
            ),
          ],
        ),
        child: Material(
          color: AppColors.card,
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Container(
              height: 46,
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.s16,
                end: AppSpacing.s8,
              ),
              child: Row(
                spacing: AppSpacing.s10,
                children: [
                  Expanded(
                    child: Text(
                      placeholder,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.searchHint,
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.searchTile,
                      borderRadius: BorderRadius.circular(AppRadius.field),
                    ),
                    alignment: Alignment.center,
                    child: const AppIcon(
                      AppIcons.search,
                      size: 19,
                      color: AppColors.blueDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two soft white rings behind the greeting (`.hhero::before`).
class _HeroRings extends CustomPainter {
  const _HeroRings();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 38
      ..color = AppColors.onColor.withValues(alpha: 0.055);
    canvas.drawCircle(const Offset(80, 0), 131, ring);
    final disc = Paint()..color = AppColors.onColor.withValues(alpha: 0.05);
    canvas.drawCircle(Offset(size.width - 105, size.height + 15), 95, disc);
  }

  @override
  bool shouldRepaint(covariant _HeroRings old) => false;
}

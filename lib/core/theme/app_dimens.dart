import 'package:flutter/painting.dart';

/// Spacing scale (`--space-*`).
abstract final class AppSpacing {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s11 = 11.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s18 = 18.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s28 = 28.0;
  static const s30 = 30.0;
}

/// Corner radii (`--radius-*`).
abstract final class AppRadius {
  static const tag = 10.0;
  static const sm = 14.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 28.0;
  static const pill = 999.0;

  // Per component (new design)
  static const card = 16.0;
  static const field = 12.0;
  static const button = 14.0;
  static const dialog = 24.0;
  static const sheet = 26.0;
  static const banner = 20.0;
  static const list = 22.0;
}

/// Fixed component sizes.
abstract final class AppSizes {
  static const controlH = 52.0;
  static const fieldH = 50.0;
  static const selectH = 48.0;
  static const buttonH = 54.0;
  static const controlHSm = 40.0;
  static const touchMin = 44.0;
  static const tabBarH = 68.0;
  static const bannerH = 140.0;
  static const homeBtn = 40.0;
  static const logoTile = 54.0;
  static const iconBtn = 42.0;
  static const headerBtn = 40.0;
  static const icon = 22.0;
}

abstract final class AppShadows {
  /// `--shadow-float: 0 10px 28px rgba(0,60,90,.14)`
  static const float = [
    BoxShadow(offset: Offset(0, 10), blurRadius: 28, color: Color(0x24003C5A)),
  ];
}

import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Type scale used by the demo (`.up-title`, `.up-h2`, ...). Font: IBM Plex Sans Arabic.
abstract final class AppText {
  /// Bundled in assets/fonts (see pubspec.yaml).
  static const fontFamily = 'IBMPlexSansArabic';

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color, [
    double height = 1.5,
  ]) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );

  /// `.up-title` 22/700 navy
  static final title = _style(22, FontWeight.w700, AppColors.navy, 1.35);

  /// `.up-hd .up-h2` 20/600 navy (screen header)
  static final header = _style(20, FontWeight.w600, AppColors.navy, 1.4);

  /// `.up-h2` 17/600 navy
  static final h2 = _style(17, FontWeight.w600, AppColors.navy, 1.4);

  static final bodyStrong = _style(15, FontWeight.w600, AppColors.ink);
  static final body = _style(14, FontWeight.w400, AppColors.ink);
  static final bodySoft = _style(13, FontWeight.w400, AppColors.inkSoft, 1.7);

  /// `.inp input`
  static final input = _style(14.5, FontWeight.w400, AppColors.ink);
  static final label = _style(14, FontWeight.w600, AppColors.ink);
  static final caption = _style(12.5, FontWeight.w400, AppColors.muted);
  static final button = _style(15, FontWeight.w600, AppColors.onColor);
  static final tab = _style(11.5, FontWeight.w500, AppColors.muted);
}

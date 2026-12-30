import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.blue,
      onPrimary: AppColors.onColor,
      secondary: AppColors.navy,
      onSecondary: AppColors.onColor,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      error: AppColors.red,
      onError: AppColors.onColor,
      outline: AppColors.controlLine,
      outlineVariant: AppColors.divider,
    );

    final pill = WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    );
    const btnSize = WidgetStatePropertyAll(Size(64, AppSizes.controlH));
    const btnPadding = WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.s24),
    );

    OutlineInputBorder field(Color c, [double width = 1.5]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: c, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.page,
      fontFamily: AppText.fontFamily,
      dividerColor: AppColors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.navy,
        titleTextStyle: AppText.header,
      ),
      // `.up-btn` (primary, blue, pill)
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: btnSize,
          padding: btnPadding,
          shape: pill,
          textStyle: WidgetStatePropertyAll(AppText.button),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? AppColors.graySoft
                : AppColors.blue,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? AppColors.muted
                : AppColors.onColor,
          ),
        ),
      ),
      // `.up-btn.ghost`
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: btnSize,
          padding: btnPadding,
          shape: pill,
          textStyle: WidgetStatePropertyAll(AppText.button),
          backgroundColor: const WidgetStatePropertyAll(AppColors.card),
          foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.controlLine, width: 1.5),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.blueInk),
          textStyle: WidgetStatePropertyAll(
            AppText.button.copyWith(color: AppColors.blueInk),
          ),
        ),
      ),
      // `.up-f input`
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.error)
              ? AppColors.fieldError
              : s.contains(WidgetState.focused)
              ? AppColors.fieldFocus
              : AppColors.card,
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.fieldH),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14,
          vertical: AppSpacing.s14,
        ),
        hintStyle: AppText.input.copyWith(color: AppColors.hint),
        labelStyle: AppText.label,
        border: field(AppColors.fieldLine, 1),
        enabledBorder: field(AppColors.fieldLine, 1),
        focusedBorder: field(AppColors.fieldFocusLine),
        errorBorder: field(AppColors.fieldErrorLine),
        focusedErrorBorder: field(AppColors.fieldErrorLine),
      ),
      // `.up-sheet`
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.overlay,
        showDragHandle: true,
        dragHandleColor: AppColors.grab,
        dragHandleSize: Size(44, 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      // `.up-dlg`
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        barrierColor: AppColors.overlay,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
      ),
      // `.up-toast`
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: AppText.body.copyWith(
          color: AppColors.onColor,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
      ),
    );
  }
}

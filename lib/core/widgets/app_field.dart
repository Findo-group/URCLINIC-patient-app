import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import '../l10n/l10n.dart';
import 'app_icon.dart';

/// Labeled form field wrapper (`.up-f`): label (with red * when required)
/// above [child].
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.red),
                ),
            ],
          ),
          style: AppText.label,
        ),
        child,
      ],
    );
  }
}

/// Red message under a field (same look as the [InputDecoration] error text).
/// For controls that are not a [TextFormField]: phone, date, gender, terms.
class AppErrorText extends StatelessWidget {
  const AppErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.s16,
      top: AppSpacing.s6,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AppColors.red),
    ),
  );
}

/// Text input styled as `.up-f input` (theme handles borders).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.keyboardType,
    this.obscure = false,
    this.maxLines = 1,
    this.maxLength,
    this.ltr = false,
    this.suffix,
    this.onChanged,
    this.errorText,
    this.readOnly = false,
    this.icon,
    this.inputFormatters,
  });

  /// Blue leading icon (`.inp svg`).
  final String? icon;
  final List<TextInputFormatter>? inputFormatters;

  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final int? maxLength;

  /// Email / password fields are typed left-to-right.
  final bool ltr;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  /// Shown as locked (e.g. the email of a Google / Apple account).
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: readOnly,
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      keyboardType: keyboardType,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      minLines: maxLines > 1 ? maxLines : null,
      maxLength: maxLength,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      textDirection: ltr ? TextDirection.ltr : null,
      // LTR text stays on the reading side of an RTL form (`.up-ltr`).
      textAlign: ltr && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      style: AppText.input,
      decoration: InputDecoration(
        hintText: hint,
        errorText: errorText,
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.s14,
                  end: AppSpacing.s10,
                ),
                child: AppIcon(icon!, size: 20, color: AppColors.blue),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: suffix,
        counterText: '',
      ),
    );
  }
}

/// Kuwait phone field (`.up-tel`): flag + "+٩٦٥" then the number, LTR.
class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    this.controller,
    this.initialValue,
    this.errorText,
    this.hint,
    this.maxLength,
    this.readOnly = false,
  });

  final TextEditingController? controller;
  final String? initialValue;

  /// Shown as locked.
  final bool readOnly;

  /// When set, the number box shows it with a phone icon.
  final String? hint;
  final String? errorText;

  /// Stops typing past this many characters.
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final box = Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: AppSizes.fieldH,
        // `.phone`: the country code and the number are two boxes.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(color: AppColors.fieldLine),
              ),
              child: Row(
                spacing: AppSpacing.s6,
                children: [
                  const KuwaitFlag(),
                  Text(
                    context.l10n.widgetKuwaitCode,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: controller,
                readOnly: readOnly,
                initialValue: controller == null ? initialValue : null,
                keyboardType: TextInputType.phone,
                maxLength: maxLength,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: AppText.input,
                // The borders come from the theme; an error on the outer
                // field only changes this box.
                decoration: InputDecoration(
                  counterText: '',
                  hintText: hint,
                  hintTextDirection: Directionality.of(context),
                  prefixIcon: hint == null
                      ? null
                      : const Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: AppSpacing.s14,
                            end: AppSpacing.s10,
                          ),
                          child: AppIcon(
                            AppIcons.phone,
                            size: 20,
                            color: AppColors.blueInk,
                          ),
                        ),
                  prefixIconConstraints: const BoxConstraints(),
                  enabledBorder: errorText == null
                      ? null
                      : Theme.of(context).inputDecorationTheme.errorBorder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (errorText == null) return box;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [box, AppErrorText(errorText!)],
    );
  }
}

/// `.up-flag` (24x16).
class KuwaitFlag extends StatelessWidget {
  const KuwaitFlag({super.key});

  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 16">'
      '<rect width="24" height="5.4" fill="#007a3d"/>'
      '<rect y="5.3" width="24" height="5.4" fill="#fff"/>'
      '<rect y="10.6" width="24" height="5.4" fill="#ce1126"/>'
      '<path d="M0 0l6 5.3v5.4L0 16z" fill="#000"/></svg>';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SvgPicture.string(_svg, width: 24, height: 16),
    );
  }
}

/// UK flag for the "English" language row (I1).
class UkFlag extends StatelessWidget {
  const UkFlag({super.key});

  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 16">'
      '<rect width="24" height="16" fill="#012169"/>'
      '<path d="M0 0l24 16M24 0L0 16" stroke="#fff" stroke-width="3.2"/>'
      '<path d="M0 0l24 16M24 0L0 16" stroke="#c8102e" stroke-width="1.2"/>'
      '<path d="M12 0v16M0 8h24" stroke="#fff" stroke-width="5"/>'
      '<path d="M12 0v16M0 8h24" stroke="#c8102e" stroke-width="3"/></svg>';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SvgPicture.string(_svg, width: 24, height: 16),
    );
  }
}

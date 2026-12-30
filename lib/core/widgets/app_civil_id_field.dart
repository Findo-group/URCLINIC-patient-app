import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/models/civil_country.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_controls.dart';
import 'app_field.dart';
import 'app_icon.dart';
import 'app_overlays.dart';

extension CivilCountryLabel on CivilCountry {
  String name(AppLocalizations copy) => switch (this) {
    CivilCountry.kw => copy.commonCountryKw,
    CivilCountry.sa => copy.commonCountrySa,
    CivilCountry.ae => copy.commonCountryAe,
    CivilCountry.qa => copy.commonCountryQa,
    CivilCountry.bh => copy.commonCountryBh,
    CivilCountry.om => copy.commonCountryOm,
  };
}

/// "١٢ رقم" / "١٠ أرقام".
String civilDigitsText(BuildContext context, CivilCountry country) => context
    .l10n
    .commonDigitCount(country.digits, context.digits(country.digits));

/// Civil ID (`.phone` in the demo): a country button, then the number.
class AppCivilIdField extends StatelessWidget {
  const AppCivilIdField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.errorText,
  });

  final TextEditingController controller;
  final CivilCountry country;
  final ValueChanged<CivilCountry> onCountryChanged;
  final String? errorText;

  Future<void> _chooseCountry(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showAppSheet<CivilCountry>(
      context,
      title: context.l10n.commonChooseCountry,
      showClose: false,
      builder: (sheet) => SingleChildScrollView(
        child: Column(
          spacing: AppSpacing.s8,
          children: [
            for (final c in CivilCountry.values)
              AppOption(
                label: c.name(sheet.l10n),
                selected: c == country,
                background: AppColors.page,
                onTap: () => Navigator.pop(sheet, c),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s8,
                  children: [
                    Text(civilDigitsText(sheet, c), style: AppText.caption),
                    CountryFlag(c),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onCountryChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final field = Row(
      // The number stays on the right of the country button, like the demo.
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        Semantics(
          button: true,
          label: context.l10n.commonChooseCountry,
          child: Material(
            color: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.field),
              side: const BorderSide(color: AppColors.fieldLine),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.field),
              onTap: () => _chooseCountry(context),
              child: Container(
                height: AppSizes.fieldH,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
                child: Row(
                  textDirection: TextDirection.ltr,
                  spacing: AppSpacing.s6,
                  children: [
                    CountryFlag(country),
                    const AppIcon(
                      AppIcons.chevronDown,
                      size: 14,
                      color: AppColors.inkSoft,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: AppTextField(
            controller: controller,
            hint: context.l10n.commonCivilIdHint(
              civilDigitsText(context, country),
            ),
            icon: AppIcons.file,
            keyboardType: TextInputType.number,
            maxLength: country.digits,
            // Arabic-Indic digits are accepted; the cubit converts them.
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
            ],
          ),
        ),
      ],
    );
    if (errorText == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [field, AppErrorText(errorText!)],
    );
  }
}

/// 22x15 flag, drawn like the demo.
class CountryFlag extends StatelessWidget {
  const CountryFlag(this.country, {super.key});

  final CivilCountry country;

  /// White serrated edge used by the Qatar and Bahrain flags.
  static String _serrated(String color, int points) {
    final h = 15 / points;
    final path = StringBuffer('M0 0H6');
    for (var i = 0; i < points; i++) {
      path.write('L8.5 ${i * h + h / 2}L6 ${(i + 1) * h}');
    }
    return '<rect width="22" height="15" fill="$color"/>'
        '<path d="${path}H0z" fill="#fff"/>';
  }

  String get _body => switch (country) {
    CivilCountry.kw =>
      '<rect width="22" height="5" fill="#007A3D"/>'
          '<rect y="5" width="22" height="5" fill="#fff"/>'
          '<rect y="10" width="22" height="5" fill="#CE1126"/>'
          '<path d="M0 0l6 5v5l-6 5z" fill="#000"/>',
    CivilCountry.sa =>
      '<rect width="22" height="15" fill="#006C35"/>'
          '<path d="M6 5.5h10M7.5 7.5h7" stroke="#fff" stroke-width="1.1"/>'
          '<rect x="6" y="10" width="10" height="1" fill="#fff"/>',
    CivilCountry.ae =>
      '<rect width="22" height="5" fill="#00732F"/>'
          '<rect y="5" width="22" height="5" fill="#fff"/>'
          '<rect y="10" width="22" height="5" fill="#000"/>'
          '<rect width="6" height="15" fill="#FF0000"/>',
    CivilCountry.qa => _serrated('#8A1538', 9),
    CivilCountry.bh => _serrated('#CE1126', 5),
    CivilCountry.om =>
      '<rect width="22" height="15" fill="#DB161B"/>'
          '<rect x="7" width="15" height="5" fill="#fff"/>'
          '<rect x="7" y="10" width="15" height="5" fill="#008000"/>',
  };

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 22 15">$_body</svg>',
      width: 22,
      height: 15,
    ),
  );
}

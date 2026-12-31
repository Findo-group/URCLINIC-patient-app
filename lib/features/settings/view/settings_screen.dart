import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../profile/cubit/profile_cubits.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/settings_card.dart';

/// I1 settings (`R.settings`): language, notifications, change password and
/// delete account in one card. The appearance row of the demo waits for the
/// dark theme.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.notificationsOn = true});

  final bool notificationsOn;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Shown while the profile is not loaded (the demo's I1-NotifOff link).
  late bool _fallbackNotifications = widget.notificationsOn;

  Future<void> _setNotifications(BuildContext context, bool on) async {
    final cubit = context.read<ProfileCubit>();
    if (cubit.state.profile == null) {
      setState(() => _fallbackNotifications = on);
      return;
    }
    final ok = await cubit.setNotifications(on);
    if (!ok && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  /// Saves on the server first; the app switches when the profile updates.
  Future<void> _setLanguage(BuildContext context, String code) async {
    if (Localizations.localeOf(context).languageCode == code) return;
    final ok = await context.read<ProfileCubit>().setLocale(code);
    if (!ok && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final restoreUntil = await showDeleteAccountDialog(context);
    if (restoreUntil != null && context.mounted) {
      context.go(AppRoutes.pendingDeletion, extra: restoreUntil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final notifications =
        context.select((ProfileCubit c) => c.state.profile?.notificationsOn) ??
        _fallbackNotifications;
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(title: copy.commonSettings),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s4,
                AppSpacing.s16,
                AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                SettingsCard(
                  children: [
                    SettingsRow(
                      icon: AppIcons.globe,
                      label: copy.settingsLanguage,
                      trailing: _LanguageSelect(
                        onSelected: (code) => _setLanguage(context, code),
                      ),
                    ),
                    SettingsRow(
                      icon: AppIcons.bell,
                      label: copy.commonNotifications,
                      trailing: AppToggle(
                        value: notifications,
                        onChanged: (v) => _setNotifications(context, v),
                      ),
                      onTap: () => _setNotifications(context, !notifications),
                    ),
                    SettingsRow(
                      icon: AppIcons.lock,
                      label: copy.settingsChangePassword,
                      chevron: true,
                      onTap: () => context.push(AppRoutes.changePassword),
                    ),
                    SettingsRow(
                      icon: AppIcons.trash,
                      label: copy.settingsDeleteAccount,
                      danger: true,
                      chevron: true,
                      onTap: () => _delete(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The language choice (`.lsel`): the flag, the name and a chevron, in a
/// soft grey box. It opens a menu with both languages.
class _LanguageSelect extends StatelessWidget {
  const _LanguageSelect({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return BlocBuilder<AppLocaleCubit, Locale>(
      builder: (context, locale) {
        final arabic = locale.languageCode == 'ar';
        return Builder(
          builder: (anchor) => Semantics(
            button: true,
            label: copy.settingsLanguage,
            child: Material(
              color: AppColors.page,
              borderRadius: BorderRadius.circular(AppRadius.tag),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.tag),
                onTap: () async {
                  final code = await showAppMenu<String>(
                    anchor,
                    selected: locale.languageCode,
                    items: [
                      ('ar', copy.settingsArabic),
                      ('en', copy.settingsEnglish),
                    ],
                  );
                  if (code != null) onSelected(code);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.s6,
                    children: [
                      arabic ? const KuwaitFlag() : const UkFlag(),
                      Text(
                        arabic ? copy.settingsArabic : copy.settingsEnglish,
                        style: AppText.label,
                      ),
                      const AppIcon(
                        AppIcons.chevronDown,
                        size: 14,
                        color: AppColors.ink,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

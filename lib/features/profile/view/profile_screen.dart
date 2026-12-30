import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_contact_sheet.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../auth/cubit/auth_session_cubit.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/profile_skeleton.dart';
import '../widgets/verify_email_banner.dart';

/// H1 profile tab (`R.profile`): the person, then a card per destination.
/// "تواصل معنا" opens the company's WhatsApp chat (`GET /app-settings`).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _contactUs(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final info = await cubit.contactInfo();
    if (!context.mounted) return;
    if (info == null) {
      showAppToast(context, context.l10n.errorsUnknown);
      return;
    }
    final choice = await showContactSheet(
      context,
      whatsapp: info.whatsappUrl != null || info.whatsapp != null,
      call: info.whatsapp != null,
    );
    if (choice == null) return;
    final opened = await cubit.contact(choice, info);
    if (!opened && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  Future<void> _resendVerification(BuildContext context) async {
    final sent = await context.read<ProfileCubit>().resendVerification();
    if (!context.mounted) return;
    showAppToast(
      context,
      sent ? context.l10n.profileVerificationSent : context.l10n.errorsUnknown,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ProfileCubit is app-level: the splash loaded it, so this opens ready.
    final copy = context.l10n;
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(title: copy.profileTitle, showBack: false),
          Expanded(
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final p = state.profile;
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s4,
                    AppSpacing.s16,
                    96 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    if (state.status == ProfileStatus.loading)
                      const ProfileSkeleton()
                    else if (state.status == ProfileStatus.failure)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s24),
                        child: AppErrorView(
                          offline: state.offline,
                          onRetry: () => context.read<ProfileCubit>().load(),
                        ),
                      )
                    else if (p != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.s14,
                        children: [
                          if (!p.emailVerified)
                            VerifyEmailBanner(
                              onResend: () => _resendVerification(context),
                            ),
                          ProfileHeaderCard(profile: p),
                          ProfileMenuItem(
                            icon: AppIcons.edit,
                            title: copy.profileEditProfile,
                            subtitle: copy.profileEditHint,
                            onTap: () => context.push(AppRoutes.editProfile),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.medFile,
                            title: copy.profileMedical,
                            subtitle: copy.profileMedicalHint,
                            onTap: () => context.push(AppRoutes.medical),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.bell,
                            title: copy.profileNotifications,
                            subtitle: copy.profileNotificationsHint,
                            badge: p.unreadNotifications,
                            onTap: () => context.push(AppRoutes.notifications),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.users,
                            title: copy.profileOtherPatient,
                            subtitle: copy.profileOtherPatientHint,
                            onTap: () => context.push(AppRoutes.patients),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.gauge,
                            title: copy.commonMyAppointments,
                            subtitle: copy.profileMyAppointmentsHint,
                            onTap: () => context.go(
                              '${AppRoutes.appointments}?tab=completed',
                            ),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.settings,
                            title: copy.commonSettings,
                            subtitle: copy.profileSettingsHint,
                            onTap: () => context.push(AppRoutes.settings),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.info,
                            title: copy.commonAbout,
                            subtitle: copy.profileAboutHint,
                            onTap: () => context.push(AppRoutes.about),
                          ),
                          ProfileMenuItem(
                            icon: AppIcons.whatsapp,
                            title: copy.commonContactUs,
                            subtitle: copy.profileContactHint,
                            onTap: () => _contactUs(context),
                          ),
                          const _LogoutItem(),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// "تسجيل خروج": a spinner replaces the chevron while it logs out.
class _LogoutItem extends StatelessWidget {
  const _LogoutItem();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthSessionCubit, AuthSessionState, bool>(
      selector: (s) => s.loggingOut,
      builder: (context, loggingOut) => ProfileMenuItem(
        icon: AppIcons.logout,
        title: context.l10n.profileLogout,
        subtitle: context.l10n.profileLogoutHint,
        danger: true,
        trailing: loggingOut
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.red,
                ),
              )
            : null,
        onTap: loggingOut
            ? null
            : () async {
                await context.read<AuthSessionCubit>().logout();
                if (context.mounted) context.go(AppRoutes.login);
              },
      ),
    );
  }
}

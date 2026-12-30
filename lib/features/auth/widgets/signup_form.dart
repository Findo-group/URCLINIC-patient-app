import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_civil_id_field.dart';
import '../../../core/widgets/app_dob_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/register_params.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';
import 'auth_widgets.dart';
import 'signup_issue_text.dart';

/// Signup inputs, terms checkbox and submit button.
/// Validation messages come from [SignupState.errors].
class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _keys = {for (final f in SignupField.values) f: GlobalKey()};

  /// Brings the first field (in form order) that has an error into view.
  void _scrollToFirstError(Map<SignupField, SignupIssue> errors) {
    for (final field in SignupField.values) {
      if (!errors.containsKey(field)) continue;
      final target = _keys[field]?.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<SignupCubit>();

    return BlocConsumer<SignupCubit, SignupState>(
      // Local validation (every press) and server errors (after the request).
      listenWhen: (a, b) =>
          (a.attempt != b.attempt) ||
          (a.status != b.status && b.status == SignupStatus.failure),
      listener: (context, state) => _scrollToFirstError(state.errors),
      builder: (context, state) {
        String? error(SignupField field) => state.errorFor(field, context);

        // `.authbody`: one column, 11 between items.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s11,
          children: [
            _IconField(
              key: _keys[SignupField.firstName],
              hint: copy.commonFirstName,
              icon: AppIcons.user,
              controller: cubit.firstName,
              errorText: error(SignupField.firstName),
            ),
            _IconField(
              key: _keys[SignupField.middleName],
              hint: copy.commonSecondName,
              icon: AppIcons.user,
              controller: cubit.middleName,
              errorText: error(SignupField.middleName),
            ),
            _IconField(
              key: _keys[SignupField.familyName],
              hint: copy.commonLastName,
              icon: AppIcons.user,
              controller: cubit.familyName,
              errorText: error(SignupField.familyName),
            ),
            AppField(
              key: _keys[SignupField.civilId],
              label: copy.authCivilId,
              required: true,
              child: AppCivilIdField(
                controller: cubit.civilId,
                country: state.civilCountry,
                onCountryChanged: cubit.setCivilCountry,
                errorText: error(SignupField.civilId),
              ),
            ),
            _IconField(
              key: _keys[SignupField.email],
              hint: copy.authEmail,
              icon: AppIcons.mail,
              controller: cubit.email,
              errorText: error(SignupField.email),
              keyboardType: TextInputType.emailAddress,
              ltr: true,
              readOnly: cubit.emailLocked,
            ),
            AppField(
              key: _keys[SignupField.birthDate],
              label: copy.commonBirthDate,
              required: true,
              child: AppDobField(
                value: state.birthDate,
                onChanged: cubit.setBirthDate,
                errorText: error(SignupField.birthDate),
              ),
            ),
            KeyedSubtree(
              key: _keys[SignupField.phone],
              child: AppPhoneField(
                controller: cubit.phone,
                maxLength: kuwaitPhoneDigits,
                hint: '${copy.authPhoneHint} *',
                errorText: error(SignupField.phone),
              ),
            ),
            AppField(
              key: _keys[SignupField.gender],
              label: copy.commonGender,
              required: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppChoiceChips<Gender>(
                    selected: state.gender,
                    onChanged: cubit.setGender,
                    options: [
                      (Gender.male, copy.commonMale),
                      (Gender.female, copy.commonFemale),
                    ],
                  ),
                  if (error(SignupField.gender) case final message?)
                    AppErrorText(message),
                ],
              ),
            ),
            if (!cubit.isSocial)
              KeyedSubtree(
                key: _keys[SignupField.password],
                child: AppPasswordField(
                  controller: cubit.password,
                  hint: '${copy.commonPassword} *',
                  errorText: error(SignupField.password),
                ),
              ),
            Column(
              key: _keys[SignupField.terms],
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AgreeTermsCheckbox(
                  value: state.agreed,
                  onChanged: cubit.setAgreed,
                  onOpenTerms: () => cubit.openLegal(LegalPage.terms),
                  onOpenPrivacy: () => cubit.openLegal(LegalPage.privacy),
                  agreePrefix: copy.authAgreePrefix,
                  termsText: copy.commonTerms,
                  andText: copy.authSignupAnd,
                  privacyText: copy.commonPrivacy,
                ),
                if (error(SignupField.terms) case final message?)
                  AppErrorText(message),
              ],
            ),
            AppButton(
              state.isSubmitting
                  ? copy.authCreatingAccount
                  : copy.authCreateAccount,
              variant: AppButtonVariant.navy,
              onPressed: cubit.submit,
              disabled: state.isSubmitting,
            ),
          ],
        );
      },
    );
  }
}

/// Required input with a blue icon; the hint is its label, as in the demo.
class _IconField extends StatelessWidget {
  const _IconField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller,
    this.errorText,
    this.keyboardType,
    this.ltr = false,
    this.readOnly = false,
  });

  final String hint;
  final String icon;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool ltr;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    hint: '$hint *',
    icon: icon,
    errorText: errorText,
    keyboardType: keyboardType,
    ltr: ltr,
    readOnly: readOnly,
  );
}

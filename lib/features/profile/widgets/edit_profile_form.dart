import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_civil_id_field.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_dob_field.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/models/civil_country.dart';
import '../../../data/models/patient.dart';
import '../../auth/cubit/signup_validator.dart';
import '../../auth/widgets/signup_issue_text.dart';
import '../cubit/edit_profile_cubit.dart';
import 'contact_otp_dialog.dart';
import 'email_password_dialog.dart';

/// Edit profile (page 17): prefilled from the app-level profile. The checks
/// are the register page's. "تحديث" saves the fields, then asks for a code
/// for a new phone or email (one dialog after the other).
class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final _keys = {for (final f in SignupField.values) f: GlobalKey()};

  late final _first = TextEditingController(text: widget.profile.firstName);
  late final _second = TextEditingController(text: widget.profile.secondName);
  late final _last = TextEditingController(text: widget.profile.lastName);
  late final _civil = TextEditingController(text: widget.profile.civilId);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(
    text: kuwaitLocalPhone(widget.profile.phone),
  );
  late final _address = TextEditingController(text: widget.profile.address);
  late CivilCountry _country = widget.profile.civilCountry;
  late DateTime _birth = widget.profile.birthDate;
  late Gender _gender = widget.profile.gender;

  late final _controllers = [
    _first,
    _second,
    _last,
    _civil,
    _email,
    _phone,
    _address,
  ];

  @override
  void initState() {
    super.initState();
    // "تحديث" and the locked contact field follow what is typed.
    for (final c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  EditProfileInput get _input => EditProfileInput(
    firstName: _first.text,
    secondName: _second.text,
    lastName: _last.text,
    civilId: _civil.text.trim().westernDigits,
    civilCountry: _country,
    email: _email.text,
    phone: _phone.text.trim().westernDigits,
    address: _address.text,
    gender: _gender,
    birthDate: _birth,
  );

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().save(_input);
  }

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

  Future<void> _showOtp(ContactChange change) async {
    final cubit = context.read<EditProfileCubit>();
    final ok = await showContactOtpDialog(context, change: change);
    if (!mounted) return;
    await cubit.otpResult(ok);
  }

  Future<void> _askPassword(PasswordRequest request) async {
    final cubit = context.read<EditProfileCubit>();
    final password = await showEmailPasswordDialog(
      context,
      wrong: request.wrong,
    );
    if (!mounted) return;
    await cubit.emailPassword(password);
  }

  Future<void> _verifyEmail() async {
    final sent = await context.read<EditProfileCubit>().sendVerification();
    if (!mounted) return;
    showAppToast(
      context,
      sent ? context.l10n.profileVerificationSent : context.l10n.errorsUnknown,
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listenWhen: (a, b) =>
          a.attempt != b.attempt ||
          (b.pending != null && a.pending != b.pending) ||
          (b.passwordRequest != null &&
              a.passwordRequest != b.passwordRequest) ||
          (b.failure != null && a.failure != b.failure) ||
          (!a.done && b.done),
      listener: (context, state) {
        if (state.done) {
          showAppToast(context, copy.profileSaved);
          context.pop();
          return;
        }
        if (state.passwordRequest != null) {
          _askPassword(state.passwordRequest!);
          return;
        }
        if (state.pending != null) {
          _showOtp(state.pending!);
          return;
        }
        if (state.failure != null) {
          showAppToast(context, state.failure!.message(copy));
        }
        _scrollToFirstError(state.errors);
      },
      builder: (context, state) {
        String? error(SignupField field) {
          final issue = state.errors[field];
          if (issue == null) return null;
          return state.serverErrors[field] ??
              signupIssueText(context, field, issue, _country);
        }

        // `.inp`: blue icon, the label is the placeholder (no label above).
        Widget text(
          SignupField field,
          String hint,
          TextEditingController controller,
          String icon, {
          bool ltr = false,
          TextInputType? keyboardType,
          Widget? suffix,
          bool readOnly = false,
        }) => KeyedSubtree(
          key: _keys[field],
          child: AppTextField(
            controller: controller,
            hint: hint,
            icon: icon,
            ltr: ltr,
            keyboardType: keyboardType,
            suffix: suffix,
            readOnly: readOnly,
            errorText: error(field),
          ),
        );

        final changes = ProfileChanges.of(_input, widget.profile);
        // Under the contact field locked while the other one is changed.
        final lockedNote = Text(copy.profileOneContact, style: AppText.caption);

        return Scaffold(
          bottomNavigationBar: AppBottomBar(
            child: AppButton(
              copy.profileUpdate,
              loading: state.saving,
              disabled: !changes.any,
              onPressed: _save,
            ),
          ),
          body: Column(
            children: [
              AppBlueHeader(title: copy.profileEditProfile),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s4,
                    AppSpacing.s16,
                    AppSpacing.s24,
                  ),
                  // `.body`: one column, 14 between items.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s14,
                    children: [
                      text(
                        SignupField.firstName,
                        copy.commonFirstName,
                        _first,
                        AppIcons.user,
                      ),
                      text(
                        SignupField.middleName,
                        copy.commonSecondName,
                        _second,
                        AppIcons.user,
                      ),
                      text(
                        SignupField.familyName,
                        copy.commonLastName,
                        _last,
                        AppIcons.user,
                      ),
                      AppField(
                        key: _keys[SignupField.civilId],
                        label: copy.authCivilId,
                        required: true,
                        child: AppCivilIdField(
                          controller: _civil,
                          country: _country,
                          onCountryChanged: (c) => setState(() => _country = c),
                          errorText: error(SignupField.civilId),
                        ),
                      ),
                      text(
                        SignupField.email,
                        copy.authEmail,
                        _email,
                        AppIcons.mail,
                        ltr: true,
                        keyboardType: TextInputType.emailAddress,
                        readOnly: changes.phone,
                        // `.unv`: inside the field, at its end.
                        suffix: !widget.profile.emailVerified && !changes.email
                            ? Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: AppSpacing.s8,
                                ),
                                child: GestureDetector(
                                  onTap: _verifyEmail,
                                  child: AppTag(
                                    copy.profileEmailNotVerified,
                                    tone: AppTagTone.warn,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      if (changes.phone) lockedNote,
                      KeyedSubtree(
                        key: _keys[SignupField.phone],
                        child: AppPhoneField(
                          controller: _phone,
                          maxLength: kuwaitPhoneDigits,
                          hint: copy.authPhoneHint,
                          readOnly: changes.email,
                          errorText: error(SignupField.phone),
                        ),
                      ),
                      if (changes.email) lockedNote,
                      AppTextField(
                        controller: _address,
                        hint: copy.commonAddress,
                        maxLength: maxAddressLength,
                      ),
                      AppField(
                        key: _keys[SignupField.gender],
                        label: copy.commonGender,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppChoiceChips<Gender>(
                              selected: _gender,
                              onChanged: (g) => setState(() => _gender = g),
                              options: [
                                (Gender.male, copy.commonMale),
                                (Gender.female, copy.commonFemale),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AppField(
                        key: _keys[SignupField.birthDate],
                        label: copy.commonBirthDate,
                        child: AppDobField(
                          value: _birth,
                          onChanged: (d) => setState(() => _birth = d),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

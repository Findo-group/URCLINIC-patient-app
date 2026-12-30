import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_civil_id_field.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_dob_field.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/patient.dart';
import '../cubit/patient_form_cubit.dart';

/// H5 / H6 fields (`R.addpatient`): names, civil ID, birth date, gender,
/// relation, optional phone and medical files.
///
/// The star marks what the server requires: first name, birth date, gender
/// and relation. Everything else is optional and only checked when filled.
class PatientForm extends StatefulWidget {
  const PatientForm({super.key, required this.state, required this.editing});

  final PatientFormState state;
  final bool editing;

  @override
  State<PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends State<PatientForm> {
  // Filled once from the loaded state: later changes come from the user.
  late final _first = TextEditingController(text: widget.state.firstName);
  late final _second = TextEditingController(text: widget.state.secondName);
  late final _last = TextEditingController(text: widget.state.lastName);
  late final _civil = TextEditingController(text: widget.state.civilId);
  late final _phone = TextEditingController(text: widget.state.phone);

  @override
  void initState() {
    super.initState();
    final cubit = context.read<PatientFormCubit>();
    _first.addListener(() => cubit.setFirstName(_first.text));
    _second.addListener(() => cubit.setSecondName(_second.text));
    _last.addListener(() => cubit.setLastName(_last.text));
    _civil.addListener(() => cubit.setCivilId(_civil.text));
    _phone.addListener(() => cubit.setPhone(_phone.text));
  }

  @override
  void dispose() {
    for (final c in [_first, _second, _last, _civil, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  PatientFormState get _s => widget.state;

  /// The message for a check made before sending, or the server's message
  /// for [serverKey] (e.g. `name.first`).
  String? _error(PatientField field, {String? serverKey}) {
    final copy = context.l10n;
    final issue = _s.errors[field];
    if (issue != null) {
      return switch (issue) {
        PatientIssue.required => copy.authFieldRequired,
        PatientIssue.civilId => copy.authCivilIdLength(
          _s.civilCountry.name(copy),
          civilDigitsText(context, _s.civilCountry),
        ),
        PatientIssue.phoneInvalid => copy.authPhoneInvalid,
        PatientIssue.phoneLength => copy.authPhoneLength(
          context.digits(kuwaitPhoneDigits),
        ),
      };
    }
    return serverKey == null ? null : _s.failure?.fieldErrors[serverKey];
  }

  Future<void> _pickFiles() async {
    final cubit = context.read<PatientFormCubit>();
    final source = await showPickSourceSheet(
      context,
      title: context.l10n.pickerAddFiles,
    );
    if (source != null) cubit.addFiles();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PatientFormCubit>();
    final copy = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s4,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s11,
          children: [
            AppField(
              label: copy.commonFirstName,
              required: true,
              child: AppTextField(
                controller: _first,
                hint: copy.commonFirstName,
                errorText: _error(
                  PatientField.firstName,
                  serverKey: 'name.first',
                ),
              ),
            ),
            AppField(
              label: copy.commonSecondName,
              child: AppTextField(
                controller: _second,
                hint: copy.commonSecondName,
                errorText: _s.failure?.fieldErrors['name.middle'],
              ),
            ),
            AppField(
              label: copy.commonLastName,
              child: AppTextField(
                controller: _last,
                hint: copy.commonLastName,
                errorText: _s.failure?.fieldErrors['name.family'],
              ),
            ),
            AppField(
              label: copy.authCivilId,
              child: AppCivilIdField(
                controller: _civil,
                country: _s.civilCountry,
                onCountryChanged: cubit.setCivilCountry,
                errorText: _error(PatientField.civilId, serverKey: 'civilId'),
              ),
            ),
            AppField(
              label: copy.commonBirthDate,
              required: true,
              child: AppDobField(
                value: _s.birthDate,
                onChanged: cubit.setBirthDate,
                errorText: _error(
                  PatientField.birthDate,
                  serverKey: 'birthDate',
                ),
              ),
            ),
            AppField(
              label: copy.commonGender,
              required: true,
              child: _Choices<Gender>(
                selected: _s.gender,
                onChanged: cubit.setGender,
                options: [
                  (Gender.male, copy.commonMale),
                  (Gender.female, copy.commonFemale),
                ],
                errorText: _error(PatientField.gender),
              ),
            ),
            AppField(
              label: copy.profileRelation,
              required: true,
              child: _Choices<Relationship>(
                selected: _s.relationship,
                onChanged: cubit.setRelationship,
                options: [
                  for (final r in Relationship.choices) (r, r.label(copy)),
                ],
                errorText: _s.errors.containsKey(PatientField.relationship)
                    ? copy.profileChooseRelation
                    : null,
              ),
            ),
            AppField(
              label: copy.profileContactDetails,
              child: AppPhoneField(
                controller: _phone,
                maxLength: kuwaitPhoneDigits,
                errorText: _error(PatientField.phone, serverKey: 'phone'),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                Text(copy.profileMedicalFiles, style: AppText.label),
                for (final f in _s.files)
                  AppFileChip(name: f, onRemove: () => cubit.removeFile(f)),
                AppAddButton(copy.pickerAddFiles, onPressed: _pickFiles),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// A group of chips with the error under it (`.seg` in the demo).
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppChoiceChips<T>(
        options: options,
        selected: selected,
        onChanged: onChanged,
      ),
      if (errorText != null) AppErrorText(errorText!),
    ],
  );
}

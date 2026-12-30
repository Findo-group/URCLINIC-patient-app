import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/appointment.dart';

/// "الموقع" and "اتصل بالعيادة" under the details of any booking. A button is
/// disabled when the server sent no link / phone for the branch.
class ClinicActions extends StatelessWidget {
  const ClinicActions({super.key, required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        AppButton(
          context.l10n.emergencyLocation,
          icon: AppIcons.pin,
          disabled: a.mapsUrl == null,
          onPressed: () => ExternalLauncher.maps(a.mapsUrl!),
        ),
        AppButton(
          context.l10n.emergencyCallClinic,
          variant: AppButtonVariant.ghost,
          icon: AppIcons.phone,
          disabled: a.clinicPhone == null,
          onPressed: () => ExternalLauncher.call(a.clinicPhone!),
        ),
      ],
    );
  }
}

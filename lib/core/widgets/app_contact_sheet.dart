import 'package:flutter/material.dart';

import '../../data/models/app_settings.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import 'app_overlays.dart';

/// "تواصل معنا" sheet: pick WhatsApp or a phone call. An option the caller has
/// no value for is left out. Returns null when dismissed; the caller opens it.
Future<ContactChoice?> showContactSheet(
  BuildContext context, {
  bool whatsapp = true,
  bool call = true,
}) {
  final copy = context.l10n;
  Widget option(BuildContext ctx, ContactChoice c, String icon, String label) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, c),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: AppIcon(icon, color: AppColors.blue),
            ),
            Text(label, style: AppText.bodyStrong),
          ],
        ),
      ),
    );
  }

  return showAppSheet<ContactChoice>(
    context,
    title: copy.commonContactUs,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (whatsapp)
          option(
            ctx,
            ContactChoice.whatsapp,
            AppIcons.whatsapp,
            copy.contactWhatsapp,
          ),
        if (call)
          option(ctx, ContactChoice.call, AppIcons.phone, copy.contactCall),
      ],
    ),
  );
}

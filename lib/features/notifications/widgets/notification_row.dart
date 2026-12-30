import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../data/models/app_notification.dart';
import 'notification_texts.dart';

/// One notification card (`.nrow`): a blue dot and a tinted background while
/// it is unread, then the title, the text and how long ago.
class NotificationRow extends StatelessWidget {
  const NotificationRow({super.key, required this.n, this.onTap});

  final AppNotification n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = n.bodyOf(l10n);
    final r = BorderRadius.circular(AppRadius.card);
    return Material(
      color: n.read ? AppColors.card : AppColors.unreadTint,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () {},
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: AppSpacing.s6),
                decoration: BoxDecoration(
                  color: n.read ? Colors.transparent : AppColors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(
                      n.titleOf(l10n),
                      style: AppText.bodyStrong.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue,
                      ),
                    ),
                    if (body.isNotEmpty)
                      Text(
                        body,
                        style: AppText.body.copyWith(
                          fontSize: 12.5,
                          height: 1.6,
                        ),
                      ),
                    Text(
                      n.agoText(l10n),
                      style: AppText.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

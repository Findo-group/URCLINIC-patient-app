import '../../core/router/app_routes.dart';
import '../models/app_notification.dart';
import 'server_text.dart';

/// Maps one item of GET /notifications to [AppNotification].
///
/// Kinds and payloads of GET /notifications (patient-v1.yaml):
/// `appointment_confirmed {appointmentId, day, time}`,
/// `appointment_cancelled {appointmentId, reason, by}` (no `by` = the clinic),
/// `appointment_reminder {appointmentId, title, body}` and
/// `broadcast {title, body, notificationId}`. Where the server sends no title
/// or body the screen builds them from ARB; an unknown `kind` becomes
/// [NotificationType.unknown].
abstract final class NotificationMapper {
  static AppNotification map(Map<String, dynamic> json, String lang) {
    final payload = (json['payload'] as Map?)?.cast<String, dynamic>() ?? {};
    final type = typeOf(json['kind'], by: payload['by']);
    final reason = _text(payload['reason'], lang).trim();
    final number = _int(
      payload['appointmentNumber'] ??
          payload['appointmentId'] ??
          payload['number'],
    );
    final title = _text(payload['title'], lang);

    return AppNotification(
      id: _int(json['id']) ?? 0,
      type: type,
      title: title.isEmpty ? null : title,
      body: _text(payload['body'] ?? payload['message'], lang),
      createdAt:
          DateTime.tryParse('${json['createdAt'] ?? ''}')?.toLocal() ??
          DateTime.now(),
      read: json['seen'] == true,
      appointmentNumber: number,
      appointmentAt: DateTime.tryParse(
        '${payload['day'] ?? ''}T${payload['time'] ?? ''}:00',
      ),
      deepLink: _deepLink(type, number),
      reason: type == NotificationType.clinicCancelled && reason.isNotEmpty
          ? reason
          : null,
    );
  }

  /// Tolerant to `snake_case`, `camelCase` and `kebab-case`.
  static NotificationType typeOf(Object? kind, {Object? by}) {
    final k = '$kind'.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    return switch (k) {
      'appointmentconfirmed' ||
      'bookingconfirmed' ||
      'booking' ||
      'newbooking' => NotificationType.bookingConfirmed,
      'cliniccancelled' ||
      'cliniccancellation' ||
      'doctorremoved' => NotificationType.clinicCancelled,
      'patientcancelled' || 'cancelled' => NotificationType.cancelled,
      'appointmentcancelled' =>
        by == 'patient'
            ? NotificationType.cancelled
            : NotificationType.clinicCancelled,
      'appointmentreminder' => NotificationType.reminder,
      'reminder2h' || 'reminder2hours' => NotificationType.reminder2h,
      'reminder24h' || 'reminder24hours' => NotificationType.reminder24h,
      'accountdeletion' || 'accountdeleted' => NotificationType.accountDeletion,
      'admin' ||
      'broadcast' ||
      'campaign' ||
      'offer' ||
      'marketing' => NotificationType.admin,
      _ => NotificationType.unknown,
    };
  }

  /// Where a tap goes (KB: Patient notification routing).
  static String? _deepLink(NotificationType type, int? number) {
    final appointment = number == null
        ? null
        : '${AppRoutes.appointment}?number=$number';
    return switch (type) {
      NotificationType.bookingConfirmed ||
      NotificationType.reminder2h ||
      NotificationType.reminder24h ||
      NotificationType.reminder ||
      NotificationType.cancelled ||
      NotificationType.clinicCancelled => appointment,
      NotificationType.accountDeletion => AppRoutes.pendingDeletion,
      NotificationType.admin => AppRoutes.home,
      NotificationType.unknown => null,
    };
  }

  /// A plain string, or a `{ar, en}` map.
  static String _text(Object? v, String lang) =>
      v is String ? v : serverText(v, lang);

  static int? _int(Object? v) => v is int ? v : int.tryParse('$v');
}

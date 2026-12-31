import '../mock/mock_data.dart';
import '../models/app_notification.dart';

abstract interface class NotificationRepository {
  /// GET /notifications?page=. Page 1 starts a new list.
  Future<NotificationsPage> list({int page = 1});

  /// The pages already loaded, in [lang], with no request. Null before the
  /// first load.
  List<AppNotification>? localized(String lang);

  /// GET /notifications/{id}, for a tapped push.
  Future<AppNotification> byId(int id);

  /// GET /notifications/unread-count.
  Future<int> unreadCount();

  /// POST /notifications/{id}/seen.
  Future<void> markSeen(int id);

  /// POST /notifications/seen-all: every notification, loaded or not.
  Future<void> markAllSeen();
}

class MockNotificationRepository implements NotificationRepository {
  var _items = MockData.notifications;

  @override
  Future<NotificationsPage> list({int page = 1}) async =>
      NotificationsPage(items: _items, page: 1, lastPage: 1);

  @override
  List<AppNotification>? localized(String lang) => _items;

  @override
  Future<AppNotification> byId(int id) async =>
      _items.firstWhere((n) => n.id == id);

  @override
  Future<int> unreadCount() async => _items.where((n) => !n.read).length;

  @override
  Future<void> markSeen(int id) async {
    _items = [for (final n in _items) n.id == id ? n.copyWith(read: true) : n];
  }

  @override
  Future<void> markAllSeen() async {
    _items = [for (final n in _items) n.copyWith(read: true)];
  }
}

import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_routes.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../data/repositories/push_repository.dart';

class PushState extends Equatable {
  const PushState({this.link, this.changes = 0});

  /// Screen of a tapped push, waiting to be opened.
  final String? link;

  /// Grows when the unread notifications may have changed.
  final int changes;

  @override
  List<Object?> get props => [link, changes];
}

/// Push notifications of the signed-in account.
class PushCubit extends Cubit<PushState> {
  PushCubit(this._push, this._notifications) : super(const PushState());

  final PushRepository _push;
  final NotificationRepository _notifications;
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _asked = false;

  /// Signed in: registers the device and listens to its pushes.
  Future<void> start() async {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions.addAll([
      _push.tokenRefresh.listen((_) => _push.register()),
      _push.received.listen((_) => _changed()),
      _push.opened.listen(_open),
    ]);
    await _push.register();
    final first = await _push.initialOpened();
    if (first != null) await _open(first);
  }

  /// Asks for the permission, once per sign-in.
  Future<void> askPermission() async {
    if (_asked) return;
    _asked = true;
    await _push.requestPermission();
    await _push.register();
  }

  /// "لاحقاً": do not ask during this sign-in.
  void later() => _asked = true;

  /// Signed out.
  Future<void> stop() async {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    _subscriptions.clear();
    _asked = false;
    emit(const PushState());
    await _push.forget();
  }

  /// The screen showed [PushState.link].
  void linkOpened() => emit(PushState(changes: state.changes));

  /// Opens what a tapped push is about; the notifications list when that
  /// cannot be read.
  Future<void> _open(int? id) async {
    var link = AppRoutes.notifications;
    if (id != null) {
      try {
        final n = await _notifications.byId(id);
        link = n.deepLink ?? link;
        await _notifications.markSeen(id);
      } catch (e, s) {
        developer.log('Open push failed', error: e, stackTrace: s);
      }
    }
    if (!isClosed) emit(PushState(link: link, changes: state.changes + 1));
  }

  void _changed() {
    if (!isClosed) {
      emit(PushState(link: state.link, changes: state.changes + 1));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    return super.close();
  }
}

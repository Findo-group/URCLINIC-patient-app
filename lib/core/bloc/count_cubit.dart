import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

/// [count] is null while unknown.
typedef CountState = ({int? count, bool counting});

/// "عرض النتائج (n)" of a filter sheet, asked from the server once the choice
/// stops changing.
class CountCubit<F> extends Cubit<CountState> {
  CountCubit(this._count, F initial) : super((count: null, counting: true)) {
    _ask(initial);
  }

  static const delay = Duration(milliseconds: 400);

  final Future<int> Function(F filter) _count;
  Timer? _timer;
  int _request = 0;

  void pick(F filter) {
    _timer?.cancel();
    _request++;
    emit((count: null, counting: true));
    _timer = Timer(delay, () => _ask(filter));
  }

  Future<void> _ask(F filter) async {
    final request = ++_request;
    int? total;
    try {
      total = await _count(filter);
    } catch (e, s) {
      // The button then shows no number.
      developer.log('Filter count failed', error: e, stackTrace: s);
    }
    // A late answer for a choice that changed meanwhile.
    if (isClosed || request != _request) return;
    emit((count: total, counting: false));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

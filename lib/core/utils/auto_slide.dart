import 'dart:async';

/// Calls [onTick] every [every] (the demo's `autoSlide`: banners and clinic
/// photos move on their own every 4 seconds). [touch] pauses it for [pause],
/// so it never moves what the user is dragging.
class AutoSlide {
  AutoSlide({
    required this.onTick,
    this.every = const Duration(seconds: 4),
    this.pause = const Duration(seconds: 6),
  }) {
    _timer = Timer.periodic(every, (_) {
      if (DateTime.now().isBefore(_pausedUntil)) return;
      onTick();
    });
  }

  final void Function() onTick;
  final Duration every;
  final Duration pause;

  late final Timer _timer;
  DateTime _pausedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  void touch() => _pausedUntil = DateTime.now().add(pause);

  void dispose() => _timer.cancel();
}

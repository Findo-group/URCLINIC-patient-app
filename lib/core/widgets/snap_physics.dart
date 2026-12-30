import 'package:flutter/material.dart';

/// Scroll physics that stops on an item edge, [step] pixels apart
/// (`scroll-snap-type: x mandatory`).
class SnapPhysics extends ScrollPhysics {
  const SnapPhysics(this.step, {super.parent});

  final double step;

  @override
  SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      SnapPhysics(step, parent: buildParent(ancestor));

  double _target(ScrollMetrics m, double velocity) {
    final page = m.pixels / step;
    final snapped = (velocity.abs() < toleranceFor(m).velocity)
        ? page.roundToDouble()
        : (velocity > 0 ? page.ceilToDouble() : page.floorToDouble());
    return (snapped * step).clamp(m.minScrollExtent, m.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final target = _target(position, velocity);
    if (target == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: toleranceFor(position),
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

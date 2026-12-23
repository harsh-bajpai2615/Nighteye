import 'dart:collection';

import '../detector/detector.dart';

class GlareEvent {
  const GlareEvent(this.start, this.seconds);

  final double start, seconds;
}

/// Turns oncoming lights that bloom past [minArea] pixels into glare events.
class GlareTracker {
  GlareTracker({this.minArea = 250});

  final int minArea;
  final _recent = Queue<bool>();
  double? _start;
  double _last = 0;

  static const _on = 3, _window = 5, _gap = 1.0, _longest = 120.0;

  bool get active => _start != null;

  /// Returns an event when one has just ended.
  GlareEvent? next(Decision decision, double seconds) {
    final hit = decision.lights.any((l) => l.kind == LightKind.oncoming && l.area >= minArea);
    _recent.add(hit);
    if (_recent.length > _window) _recent.removeFirst();
    if (hit) _last = seconds;
    if (_start == null) {
      if (_recent.where((v) => v).length >= _on) _start = seconds;
      return null;
    }
    if (seconds - _last < _gap && seconds - _start! < _longest) return null;
    return finish();
  }

  GlareEvent? finish() {
    final start = _start;
    _start = null;
    _recent.clear();
    if (start == null) return null;
    return GlareEvent(start, (_last - start).clamp(0.1, _longest).toDouble());
  }
}

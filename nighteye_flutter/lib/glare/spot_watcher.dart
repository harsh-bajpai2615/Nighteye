import 'package:latlong2/latlong.dart';
import 'package:nighteye_client/nighteye_client.dart';

const minReports = 3;

/// Says when the car is closing in on a place where others were dazzled.
class SpotWatcher {
  static const _warnAt = 500.0, _again = Duration(minutes: 10);
  static const _distance = Distance();

  final _before = <(double, double), double>{};
  final _warned = <(double, double), DateTime>{};

  GlareSpot? next(LatLng here, List<GlareSpot> spots, DateTime now) {
    GlareSpot? nearest;
    var nearestAt = _warnAt;
    for (final s in spots) {
      if (s.reports < minReports || s.replay) continue;
      final key = (s.latitude, s.longitude);
      final metres = _distance.as(LengthUnit.Meter, here, LatLng(s.latitude, s.longitude));
      final closing = metres < (_before[key] ?? 0);
      _before[key] = metres;
      final last = _warned[key];
      if (!closing || metres > nearestAt || (last != null && now.difference(last) < _again)) {
        continue;
      }
      nearest = s;
      nearestAt = metres;
    }
    if (nearest != null) _warned[(nearest.latitude, nearest.longitude)] = now;
    return nearest;
  }
}

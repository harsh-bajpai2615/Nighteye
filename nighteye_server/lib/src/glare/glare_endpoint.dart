import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

const _channel = 'glare';
const _maxSpan = 2.0;
const _maxRows = 5000;
const _sameEvent = Duration(seconds: 5);
const _oldest = Duration(days: 7);

double toGrid(double degrees) => (degrees * 1000).roundToDouble() / 1000;

class GlareEndpoint extends Endpoint {
  /// Saves one glare event and sends it to every open map.
  /// Takes no name, account or device id. Phones without signal send later, so
  /// [seenAt] comes from the phone and sending the same event twice is harmless.
  Future<GlareReport> report(
    Session session,
    double latitude,
    double longitude,
    double seconds,
    DateTime seenAt, {
    required bool replay,
  }) async {
    if (!(latitude.abs() <= 90 && longitude.abs() <= 180)) {
      throw GlareException(message: 'That is not a place on the map.');
    }
    if (!(seconds > 0 && seconds <= 120)) {
      throw GlareException(message: 'Glare must last between 0 and 120 seconds.');
    }
    final lat = toGrid(latitude), lon = toGrid(longitude);
    final now = DateTime.now().toUtc(), at = seenAt.toUtc();
    if (at.isAfter(now.add(const Duration(minutes: 5))) || at.isBefore(now.subtract(_oldest))) {
      throw GlareException(message: 'That report is too old or has the wrong time.');
    }

    final saved = await session.db.transaction((tx) async {
      final recent = await GlareReport.db.findFirstRow(
        session,
        where: (t) =>
            t.latitude.equals(lat) &
            t.longitude.equals(lon) &
            t.replay.equals(replay) &
            t.seenAt.between(at.subtract(_sameEvent), at.add(_sameEvent)),
        transaction: tx,
      );
      if (recent != null) return (recent, false);
      final row = GlareReport(
        latitude: lat,
        longitude: lon,
        seconds: seconds,
        seenAt: at,
        replay: replay,
      );
      return (await GlareReport.db.insertRow(session, row, transaction: tx), true);
    });
    if (saved.$2) await session.messages.postMessage(_channel, saved.$1);
    return saved.$1;
  }

  /// Glare spots inside a map view, worst first.
  Future<List<GlareSpot>> spots(
    Session session,
    double south,
    double west,
    double north,
    double east, {
    required int days,
  }) async {
    if (!(north > south && east > west && north - south <= _maxSpan && east - west <= _maxSpan)) {
      throw GlareException(message: 'Zoom in to load glare spots.');
    }
    final since = DateTime.now().toUtc().subtract(Duration(days: days.clamp(1, 90)));
    final rows = await GlareReport.db.find(
      session,
      where: (t) =>
          t.latitude.between(south, north) & t.longitude.between(west, east) & (t.seenAt > since),
      orderBy: (t) => t.seenAt.desc(),
      limit: _maxRows,
    );
    final spots = <(double, double, bool), GlareSpot>{};
    for (final r in rows) {
      final spot = spots.putIfAbsent(
        (r.latitude, r.longitude, r.replay),
        () => GlareSpot(
          latitude: r.latitude,
          longitude: r.longitude,
          reports: 0,
          seconds: 0,
          lastSeen: r.seenAt,
          replay: r.replay,
        ),
      );
      spot.reports++;
      spot.seconds += r.seconds;
    }
    return spots.values.toList()..sort((a, b) => b.reports.compareTo(a.reports));
  }

  /// New reports as they arrive.
  Stream<GlareReport> watch(Session session) =>
      session.messages.createStream<GlareReport>(_channel);
}

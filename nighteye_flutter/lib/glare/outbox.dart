import 'dart:convert';

import 'package:nighteye_client/nighteye_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PendingReport {
  const PendingReport(this.latitude, this.longitude, this.seconds, this.seenAt, this.replay);

  final double latitude, longitude, seconds;
  final DateTime seenAt;
  final bool replay;

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lon': longitude,
    's': seconds,
    'at': seenAt.toUtc().toIso8601String(),
    'replay': replay,
  };

  factory PendingReport.fromJson(Map<String, dynamic> j) => PendingReport(
    (j['lat'] as num).toDouble(),
    (j['lon'] as num).toDouble(),
    (j['s'] as num).toDouble(),
    DateTime.parse(j['at'] as String),
    j['replay'] as bool,
  );
}

typedef Send = Future<void> Function(PendingReport report);

/// Keeps reports on the phone until the server has them. Night highways often
/// have no signal.
class Outbox {
  Outbox(this._send);

  factory Outbox.to(Client client) => Outbox(
    (r) => client.glare.report(r.latitude, r.longitude, r.seconds, r.seenAt, replay: r.replay),
  );

  final Send _send;
  static const _key = 'outbox', _limit = 500;
  Future<void> _queue = Future.value();

  Future<List<PendingReport>> pending() async {
    final saved = (await SharedPreferences.getInstance()).getStringList(_key) ?? [];
    return [for (final s in saved) PendingReport.fromJson(jsonDecode(s) as Map<String, dynamic>)];
  }

  Future<void> _save(List<PendingReport> all) async {
    final kept = all.length > _limit ? all.sublist(all.length - _limit) : all;
    await (await SharedPreferences.getInstance()).setStringList(
      _key,
      [for (final r in kept) jsonEncode(r)],
    );
  }

  /// The place is rounded here, so the exact position never leaves the phone.
  Future<void> add(PendingReport r) => _inTurn(() async {
    double grid(double v) => (v * 1000).roundToDouble() / 1000;
    final rounded = PendingReport(
      grid(r.latitude),
      grid(r.longitude),
      r.seconds,
      r.seenAt,
      r.replay,
    );
    await _save([...await pending(), rounded]);
    await _flush();
  });

  Future<void> flush() => _inTurn(_flush);

  Future<void> _flush() async {
    while (true) {
      final all = await pending();
      if (all.isEmpty) return;
      try {
        await _send(all.first);
      } on GlareException {
        // The server will never take this one, so drop it.
      } catch (_) {
        return;
      }
      await _save(all.sublist(1));
    }
  }

  Future<void> _inTurn(Future<void> Function() job) {
    final run = _queue.then((_) => job());
    _queue = run.catchError((_) {});
    return run;
  }
}

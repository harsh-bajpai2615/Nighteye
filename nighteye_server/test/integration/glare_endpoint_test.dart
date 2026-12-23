import 'package:nighteye_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

DateTime now() => DateTime.now().toUtc();

void main() {
  withServerpod('Glare', (sessionBuilder, endpoints) {
    final glare = endpoints.glare;

    test('stores a report on the grid, not at the exact place', () async {
      final r = await glare.report(sessionBuilder, 19.131234, 72.915678, 2.5, now(), replay: false);
      expect((r.latitude, r.longitude), (19.131, 72.916));
      expect(r.replay, isFalse);
    });

    test('adds up reports in the same square', () async {
      final session = sessionBuilder.build();
      await GlareReport.db.insert(session, [
        for (final minutes in [1, 2, 3])
          GlareReport(
            latitude: 19.131,
            longitude: 72.916,
            seconds: 2,
            seenAt: now().subtract(Duration(minutes: minutes)),
            replay: false,
          ),
        GlareReport(latitude: 19.14, longitude: 72.92, seconds: 1, seenAt: now(), replay: false),
      ]);
      final spots = await glare.spots(sessionBuilder, 19, 72, 20, 73, days: 30);
      expect(spots.map((s) => (s.reports, s.seconds)), [(3, 6.0), (1, 1.0)]);
    });

    test('leaves out old reports and other places', () async {
      final session = sessionBuilder.build();
      final old = DateTime.now().toUtc().subtract(const Duration(days: 40));
      await GlareReport.db.insertRow(
        session,
        GlareReport(latitude: 19.131, longitude: 72.916, seconds: 2, seenAt: old, replay: false),
      );
      await glare.report(sessionBuilder, 28.6, 77.2, 2, now(), replay: false);
      expect(await glare.spots(sessionBuilder, 19, 72, 20, 73, days: 30), isEmpty);
      expect(await glare.spots(sessionBuilder, 19, 72, 20, 73, days: 60), hasLength(1));
    });

    test('keeps recorded clips apart from drives', () async {
      await glare.report(sessionBuilder, 19.131, 72.916, 2, now(), replay: false);
      await glare.report(sessionBuilder, 19.131, 72.916, 2, now(), replay: true);
      final spots = await glare.spots(sessionBuilder, 19, 72, 20, 73, days: 30);
      expect(spots.map((s) => s.replay).toSet(), {true, false});
    });

    test('counts a repeat within five seconds once', () async {
      final a = await glare.report(sessionBuilder, 19.131, 72.916, 2, now(), replay: false);
      final b = await glare.report(sessionBuilder, 19.1311, 72.9161, 2, now(), replay: false);
      expect(b.id, a.id);
    });

    test('keeps the time from the phone, and refuses a wrong clock', () async {
      final at = now().subtract(const Duration(hours: 3));
      final r = await glare.report(sessionBuilder, 19.131, 72.916, 2, at, replay: false);
      expect(r.seenAt.difference(at).inMilliseconds, 0);
      for (final wrong in [at.subtract(const Duration(days: 8)), at.add(const Duration(days: 1))]) {
        await expectLater(
          glare.report(sessionBuilder, 19.131, 72.916, 2, wrong, replay: false),
          throwsA(isA<GlareException>()),
        );
      }
    });

    test('rejects impossible input', () async {
      for (final (lat, lon, seconds) in [
        (91.0, 0.0, 1.0),
        (0.0, 181.0, 1.0),
        (0.0, 0.0, 0.0),
        (0.0, 0.0, 121.0),
      ]) {
        await expectLater(
          glare.report(sessionBuilder, lat, lon, seconds, now(), replay: false),
          throwsA(isA<GlareException>()),
          reason: '$lat $lon $seconds',
        );
      }
      await expectLater(
        glare.spots(sessionBuilder, 0, 0, 80, 80, days: 30),
        throwsA(isA<GlareException>()),
      );
    });

    test('sends a new report to an open map', () async {
      final next = glare.watch(sessionBuilder).first;
      await flushEventQueue();
      final sent = await glare.report(sessionBuilder, 19.131, 72.916, 2, now(), replay: false);
      expect((await next.timeout(const Duration(seconds: 5))).id, sent.id);
    });
  });
}

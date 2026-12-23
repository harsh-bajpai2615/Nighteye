import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nighteye/detector/detector.dart';
import 'package:nighteye/drive/frames.dart';
import 'package:nighteye/drive/glare_tracker.dart';
import 'package:nighteye/drive/replay_clip.dart';
import 'package:nighteye/glare/outbox.dart';
import 'package:nighteye/glare/spot_watcher.dart';
import 'package:nighteye_client/nighteye_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

Decision saw(int area, [LightKind kind = LightKind.oncoming]) =>
    Decision(Beam.dip, [Light(320, 210, 10, 10, area, kind)], 0);

Future<(String, List<GlareEvent>)> play(String name) async {
  final frames = ReplayClip.unpack(
    ByteData.sublistView(File('assets/clips/$name.bin').readAsBytesSync()),
  );
  final detector = Detector(const DetectorConfig(driveOnLeft: false)), glare = GlareTracker();
  final seconds = List.generate(30, (_) => <Beam>[]), events = <GlareEvent>[];
  for (var i = 0; i < frames.length; i++) {
    final frame = await ReplayClip.decode(frames[i], i / 10);
    final d = detector.next(frame.rgb, frame.seconds);
    frame.image.dispose();
    seconds[i ~/ 10].add(d.beam);
    final e = glare.next(d, frame.seconds);
    if (e != null) events.add(e);
  }
  final last = glare.finish();
  if (last != null) events.add(last);
  final beams = seconds
      .map((s) => s.where((b) => b == Beam.high).length > s.length / 2 ? '.' : 'D')
      .join();
  return (beams, events);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('shrink', () {
    Uint8List bgra(int w, int h, int rowBytes, (int, int, int) Function(int, int) at) {
      final out = Uint8List(rowBytes * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final (r, g, b) = at(x, y);
          out.setAll(y * rowBytes + x * 4, [b, g, r, 255]);
        }
      }
      return out;
    }

    test('keeps red red, skips row padding and averages', () {
      final source = bgra(1280, 720, 1280 * 4 + 64, (x, y) => (x.isEven ? 200 : 100, 20, 10));
      final rgb = shrink(
        source,
        width: 1280,
        height: 720,
        rowBytes: 1280 * 4 + 64,
        red: 2,
        blue: 0,
      );
      expect(rgb.length, 640 * 360 * 3);
      expect(rgb.sublist(0, 3), [150, 20, 10]);
      expect(rgb.sublist(rgb.length - 3), [150, 20, 10]);
    });

    test('takes the middle of a taller picture', () {
      final source = bgra(640, 480, 640 * 4, (x, y) => (y >= 60 && y < 420 ? 9 : 250, 0, 0));
      final rgb = shrink(source, width: 640, height: 480, rowBytes: 640 * 4, red: 2, blue: 0);
      expect({for (var i = 0; i < rgb.length; i += 3) rgb[i]}, {9});
    });
  });

  group('glare', () {
    List<GlareEvent> run(List<int> areas, [LightKind kind = LightKind.oncoming]) {
      final t = GlareTracker();
      final out = <GlareEvent>[];
      for (var i = 0; i < areas.length; i++) {
        final e = t.next(saw(areas[i], kind), i / 10);
        if (e != null) out.add(e);
      }
      return out;
    }

    List<int> zeros(int n) => List.filled(n, 0);

    test('one event for one dazzling car', () {
      final events = run([...zeros(5), ...List.filled(10, 400), ...zeros(20)]);
      expect(events, hasLength(1));
      expect(events.single.seconds, closeTo(0.7, 0.01));
    });

    test('ignores a flash, small lamps and tail lamps', () {
      expect(run([...zeros(5), 400, 400, ...zeros(20)]), isEmpty);
      expect(run([...List.filled(20, 100), ...zeros(20)]), isEmpty);
      expect(run([...List.filled(20, 400), ...zeros(20)], LightKind.tail), isEmpty);
    });

    test('a short gap is still the same car', () {
      final areas = [...List.filled(5, 400), ...zeros(5), ...List.filled(5, 400), ...zeros(20)];
      expect(run(areas), hasLength(1));
    });

    test('never longer than the server accepts', () {
      expect(run(List.filled(1500, 400)).every((e) => e.seconds <= 120), isTrue);
    });
  });

  group('bundled clips', () {
    test('empty road: dips for the one car only, no glare', () async {
      final (beams, events) = await play('quiet05');
      expect(beams, '...........DDDDDDDD...........');
      expect(events, isEmpty);
    });

    test('steady traffic: always dipped, some glare', () async {
      final (beams, events) = await play('test04');
      expect(beams, 'D' * 30);
      expect(events, isNotEmpty);
      // ignore: avoid_print
      print([for (final e in events) '${e.start}s for ${e.seconds.toStringAsFixed(1)}s']);
    });
  });

  group('outbox', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));
    PendingReport at(double lat) => PendingReport(lat, 72.915678, 2, DateTime.utc(2026), false);

    test('rounds the place, then sends', () async {
      final sent = <PendingReport>[];
      final box = Outbox((r) async => sent.add(r));
      await box.add(at(19.131234));
      expect((sent.single.latitude, sent.single.longitude), (19.131, 72.916));
      expect(await box.pending(), isEmpty);
    });

    test('keeps everything while there is no signal, then sends in order', () async {
      var signal = false;
      final sent = <double>[];
      Future<void> send(PendingReport r) async {
        if (!signal) throw const SocketException('offline');
        sent.add(r.latitude);
      }

      final box = Outbox(send);
      await Future.wait([box.add(at(1)), box.add(at(2)), box.add(at(3))]);
      expect(await box.pending(), hasLength(3));
      signal = true;
      await Outbox(send).flush();
      expect(sent, [1, 2, 3]);
      expect(await box.pending(), isEmpty);
    });

    test('a refused report does not block the next one', () async {
      final sent = <double>[];
      final box = Outbox((r) async {
        if (r.latitude == 1) throw GlareException(message: 'no');
        sent.add(r.latitude);
      });
      await box.add(at(1));
      await box.add(at(2));
      expect(sent, [2]);
      expect(await box.pending(), isEmpty);
    });
  });

  group('spot ahead', () {
    GlareSpot spot(int reports, {bool replay = false}) => GlareSpot(
      latitude: 19.13,
      longitude: 72.916,
      reports: reports,
      seconds: 1,
      lastSeen: DateTime.utc(2026),
      replay: replay,
    );
    int warnings(GlareSpot s, List<double> latitudes) {
      final w = SpotWatcher();
      return [
        for (final lat in latitudes) w.next(LatLng(lat, 72.916), [s], DateTime.utc(2026)),
      ].nonNulls.length;
    }

    const towards = [19.120, 19.124, 19.126, 19.128, 19.1295];

    test('warns once on the way in', () => expect(warnings(spot(3), towards), 1));
    test('stays quiet driving away', () {
      expect(warnings(spot(3), towards.reversed.toList()), 0);
    });
    test('stays quiet for a single report or a recorded clip', () {
      expect(warnings(spot(2), towards), 0);
      expect(warnings(spot(9, replay: true), towards), 0);
    });
  });
}

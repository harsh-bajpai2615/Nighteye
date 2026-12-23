import 'dart:convert';
import 'dart:io';

import 'package:nighteye/detector/detector.dart';

void main(List<String> args) {
  var frames = 0, sameBeam = 0, sameCounts = 0;
  final clock = Stopwatch();
  for (final dir in Directory(args.first).listSync().whereType<Directory>()) {
    final want = jsonDecode(File('${dir.path}/want.json').readAsStringSync()) as Map;
    final raw = File('${dir.path}/frames.rgb').readAsBytesSync();
    final detector = Detector(DetectorConfig(driveOnLeft: want['left'] as bool));
    const size = frameWidth * frameHeight * 3;
    for (final (i, row) in (want['rows'] as List).indexed) {
      final frame = raw.sublist(i * size, (i + 1) * size);
      clock.start();
      final d = detector.next(frame, (row['t'] as num).toDouble());
      clock.stop();
      int count(LightKind k) => d.lights.where((l) => l.kind == k).length;
      frames++;
      if (d.beam.name == (row['state'] as String).toLowerCase()) sameBeam++;
      if (count(LightKind.oncoming) == row['oncoming'] &&
          count(LightKind.tail) == row['tail'] &&
          count(LightKind.overhead) == row['overhead']) {
        sameCounts++;
      }
    }
  }
  print(
    '$frames frames, same beam $sameBeam, same light counts $sameCounts, '
    '${(clock.elapsedMicroseconds / frames / 1000).toStringAsFixed(1)} ms each',
  );
}

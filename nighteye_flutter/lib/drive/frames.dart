import 'dart:math' as math;
import 'dart:typed_data';

import '../detector/detector.dart';

/// Shrinks a camera frame to the 640 x 360 RGB frame the detector reads, using
/// the middle 16:9 part of the picture. [red], [green] and [blue] are the byte
/// offsets inside one source pixel.
Uint8List shrink(
  Uint8List source, {
  required int width,
  required int height,
  required int rowBytes,
  int pixelBytes = 4,
  int red = 0,
  int green = 1,
  int blue = 2,
}) {
  final cropW = math.min(width, height * frameWidth ~/ frameHeight);
  final cropH = math.min(height, width * frameHeight ~/ frameWidth);
  final left = (width - cropW) ~/ 2, up = (height - cropH) ~/ 2;
  final out = Uint8List(frameWidth * frameHeight * 3);
  final xs = List.generate(frameWidth + 1, (i) => left + i * cropW ~/ frameWidth);
  var o = 0;
  for (var y = 0; y < frameHeight; y++) {
    final y0 = up + y * cropH ~/ frameHeight;
    final y1 = math.max(up + (y + 1) * cropH ~/ frameHeight, y0 + 1);
    for (var x = 0; x < frameWidth; x++) {
      final x0 = xs[x], x1 = math.max(xs[x + 1], x0 + 1);
      var r = 0, g = 0, b = 0;
      for (var yy = y0; yy < y1; yy++) {
        var i = yy * rowBytes + x0 * pixelBytes;
        for (var xx = x0; xx < x1; xx++, i += pixelBytes) {
          r += source[i + red];
          g += source[i + green];
          b += source[i + blue];
        }
      }
      final n = (y1 - y0) * (x1 - x0);
      out[o++] = r ~/ n;
      out[o++] = g ~/ n;
      out[o++] = b ~/ n;
    }
  }
  return out;
}

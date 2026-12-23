import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

const frameWidth = 640;
const frameHeight = 360;

enum Beam { high, dip, lit }

enum LightKind { oncoming, tail, overhead, verge, road }

class DetectorConfig {
  const DetectorConfig({this.horizon = 0.585, this.vanishX = 0.485, this.driveOnLeft = true});

  final double horizon;
  final double vanishX;
  final bool driveOnLeft;

  static const bright = 170, peak = 205, red = 120, maxArea = 12000;
  static const bandAbove = 0.018, bandBelow = 0.10, litAbove = 0.06, hood = 0.90;
  static const onFrames = 3, holdSeconds = 1.2, litCount = 4, litHoldSeconds = 3.0;
  static const skyRows = 0.30, skyLit = 12.0, tailLeft = 0.10, tailRight = 0.08, grow = 15.0;
}

class Light {
  const Light(this.x, this.y, this.width, this.height, this.area, this.kind);

  final double x, y;
  final int width, height, area;
  final LightKind kind;
}

class Decision {
  const Decision(this.beam, this.lights, this.sky);

  final Beam beam;
  final List<Light> lights;
  final double sky;
}

/// [rgb] is a 640 x 360 frame, three bytes per pixel.
(List<Light>, double) findLights(Uint8List rgb, DetectorConfig c) {
  const w = frameWidth, h = frameHeight, n = w * h;
  final top = Uint8List(n), isRed = Uint8List(n), mask = Uint8List(n);
  final hood = (DetectorConfig.hood * h).toInt();
  for (var i = 0, p = 0; i < n; i++, p += 3) {
    final r = rgb[p], g = rgb[p + 1], b = rgb[p + 2];
    top[i] = math.max(r, math.max(g, b));
    if (r >= DetectorConfig.red && r > 2 * g && r > 2 * b) isRed[i] = 1;
    if (i < hood * w && (top[i] >= DetectorConfig.bright || isRed[i] == 1)) mask[i] = 1;
  }

  final hz = c.horizon * h, vx = c.vanishX * w, far = c.driveOnLeft ? 1 : -1;
  final out = <Light>[], stack = <int>[];
  for (var seed = 0; seed < n; seed++) {
    if (mask[seed] != 1) continue;
    var x0 = w, y0 = h, x1 = -1, y1 = -1, area = 0, sumX = 0, sumY = 0, reds = 0, brightest = 0;
    mask[seed] = 2;
    stack.add(seed);
    while (stack.isNotEmpty) {
      final i = stack.removeLast(), x = i % w, y = i ~/ w;
      area++;
      sumX += x;
      sumY += y;
      reds += isRed[i];
      brightest = math.max(brightest, top[i]);
      x0 = math.min(x0, x);
      x1 = math.max(x1, x);
      y0 = math.min(y0, y);
      y1 = math.max(y1, y);
      for (var yy = math.max(y - 1, 0); yy <= math.min(y + 1, h - 1); yy++) {
        for (var xx = math.max(x - 1, 0); xx <= math.min(x + 1, w - 1); xx++) {
          final j = yy * w + xx;
          if (mask[j] == 1) {
            mask[j] = 2;
            stack.add(j);
          }
        }
      }
    }
    if (area < 2 || area > DetectorConfig.maxArea) continue;
    final redCore = reds / area > 0.5;
    if (brightest < DetectorConfig.peak && !redCore) continue;

    var ring = 0, rs = 0, gs = 0, bs = 0;
    for (var yy = math.max(y0 - 3, 0); yy < math.min(y1 + 4, h); yy++) {
      for (var xx = math.max(x0 - 3, 0); xx < math.min(x1 + 4, w); xx++) {
        final j = yy * w + xx;
        if (top[j] < DetectorConfig.bright) {
          ring++;
          rs += rgb[j * 3];
          gs += rgb[j * 3 + 1];
          bs += rgb[j * 3 + 2];
        }
      }
    }
    final r = ring == 0 ? 1.0 : rs / ring,
        g = ring == 0 ? 1.0 : gs / ring,
        b = ring == 0 ? 1.0 : bs / ring;
    final red = redCore || (r > 1.6 * math.max(g, 1) && r > 1.6 * math.max(b, 1) && r > 60);
    final cx = sumX / area,
        cy = sumY / area,
        bw = x1 - x0 + 1,
        bh = y1 - y0 + 1,
        dx = (cx - vx) / w;
    final reach = (cx - vx) * (cx - vx) + (cy - hz) * (cy - hz);
    final near = area >= reach / (DetectorConfig.grow * DetectorConfig.grow);
    final LightKind kind;
    if (cy < hz - DetectorConfig.litAbove * h) {
      kind = LightKind.overhead;
    } else if (cy < hz - DetectorConfig.bandAbove * h) {
      kind = LightKind.verge;
    } else if (cy > hz + DetectorConfig.bandBelow * h) {
      kind = LightKind.road;
    } else if (!near) {
      kind = LightKind.verge;
    } else if (red && dx > -DetectorConfig.tailLeft && dx < DetectorConfig.tailRight) {
      kind = LightKind.tail;
    } else if (far * dx > -0.04 && !red && bw < 6 * bh && bh < 6 * bw) {
      kind = LightKind.oncoming;
    } else {
      kind = LightKind.verge;
    }
    out.add(Light(cx, cy, bw, bh, area, kind));
  }

  final sky = (DetectorConfig.skyRows * h).toInt() * w;
  var grey = 0;
  for (var i = 0, p = 0; i < sky; i++, p += 3) {
    grey += (0.299 * rgb[p] + 0.587 * rgb[p + 1] + 0.114 * rgb[p + 2]).round();
  }
  return (out, grey / sky);
}

class Detector {
  Detector([this.config = const DetectorConfig()]);

  final DetectorConfig config;
  final _recent = Queue<bool>();
  double _vehicleAt = -1e9, _litAt = -1e9;

  Decision next(Uint8List rgb, double seconds) {
    final (lights, sky) = findLights(rgb, config);
    _recent.add(lights.any((l) => l.kind == LightKind.oncoming || l.kind == LightKind.tail));
    if (_recent.length > 5) _recent.removeFirst();
    if (_recent.where((v) => v).length >= DetectorConfig.onFrames) _vehicleAt = seconds;
    final overhead = lights.where((l) => l.kind == LightKind.overhead).length;
    if (overhead >= DetectorConfig.litCount || sky > DetectorConfig.skyLit) _litAt = seconds;
    final beam = seconds - _litAt <= DetectorConfig.litHoldSeconds
        ? Beam.lit
        : seconds - _vehicleAt <= DetectorConfig.holdSeconds
        ? Beam.dip
        : Beam.high;
    return Decision(beam, lights, sky);
  }
}

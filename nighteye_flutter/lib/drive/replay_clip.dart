import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'frames.dart';

class ReplayFrame {
  const ReplayFrame(this.image, this.rgb, this.seconds);

  final ui.Image image;
  final Uint8List rgb;
  final double seconds;
}

/// A recorded drive bundled with the app: a frame count, then each JPEG with
/// its length in front of it, ten frames a second.
class ReplayClip {
  const ReplayClip(this.asset, this.title, this.detail, this.from, this.to);

  final String asset, title, detail;
  final LatLng from, to;

  /// The dataset gives where each clip starts and ends.
  LatLng placeAt(double part) => LatLng(
    from.latitude + (to.latitude - from.latitude) * part,
    from.longitude + (to.longitude - from.longitude) * part,
  );

  static const step = Duration(milliseconds: 100);

  Future<List<Uint8List>> load() async => unpack(await rootBundle.load(asset));

  static List<Uint8List> unpack(ByteData data) {
    final frames = <Uint8List>[];
    var at = 4;
    for (var i = data.getUint32(0); i > 0; i--) {
      final size = data.getUint32(at);
      frames.add(data.buffer.asUint8List(data.offsetInBytes + at + 4, size));
      at += 4 + size;
    }
    return frames;
  }

  static Future<ReplayFrame> decode(Uint8List jpeg, double seconds) async {
    final codec = await ui.instantiateImageCodec(jpeg);
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final rgba = (await image.toByteData())!;
    final rgb = shrink(
      rgba.buffer.asUint8List(),
      width: image.width,
      height: image.height,
      rowBytes: image.width * 4,
    );
    return ReplayFrame(image, rgb, seconds);
  }
}

const replayClips = [
  ReplayClip(
    'assets/clips/quiet05.bin',
    'One car on an empty road',
    'Bethera Rd, South Carolina',
    LatLng(33.225805, -79.834481),
    LatLng(33.2223, -79.827316),
  ),
  ReplayClip(
    'assets/clips/test04.bin',
    'Steady oncoming traffic',
    'N Hwy 17 Alternate, South Carolina',
    LatLng(33.259447, -79.930428),
    LatLng(33.263704, -79.923229),
  ),
];

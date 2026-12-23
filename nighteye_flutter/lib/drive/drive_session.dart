import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:nighteye_client/nighteye_client.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../detector/detector.dart';
import '../glare/outbox.dart';
import '../glare/spot_watcher.dart';
import 'frames.dart';
import 'glare_tracker.dart';
import 'replay_clip.dart';

/// Runs the detector on the camera or on a recorded clip, speaks, and saves
/// glare events.
class DriveSession extends ChangeNotifier {
  DriveSession(this._client, this._outbox);

  final Client _client;
  final Outbox _outbox;
  final _voice = FlutterTts();
  final _watcher = SpotWatcher();

  Detector _detector = Detector();
  final _glare = GlareTracker();
  Decision? decision;
  ui.Image? picture;
  CameraController? camera;
  LatLng? here;
  String? message;
  int glareCount = 0;
  bool finished = false;

  List<GlareSpot> _spots = [];
  LatLng? _spotsAround;
  StreamSubscription<Position>? _positions;
  bool _stopped = false, _busy = false;
  double _nextFrameAt = 0, _spokeAt = -10;

  bool get glaring => _glare.active;

  Future<void> openCamera() async {
    try {
      final back = (await availableCameras()).firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      if (_stopped) return controller.dispose();
      camera = controller;
      message = null;
    } on CameraException {
      message = 'nighteye needs the camera to see oncoming lights. Turn it on in Settings.';
    } on StateError {
      message = 'This device has no back camera.';
    }
    _tell();
  }

  Future<void> startCamera(DetectorConfig config) async {
    _detector = Detector(config);
    await WakelockPlus.enable();
    await _followPlace();
    final clock = Stopwatch()..start();
    await camera!.startImageStream((frame) {
      final seconds = clock.elapsedMicroseconds / 1e6;
      if (_stopped || seconds < _nextFrameAt) return;
      _nextFrameAt = seconds + 0.09;
      final plane = frame.planes.first;
      _step(
        shrink(
          plane.bytes,
          width: frame.width,
          height: frame.height,
          rowBytes: plane.bytesPerRow,
          red: 2,
          blue: 0,
        ),
        seconds,
        replay: false,
      );
    });
  }

  Future<void> startReplay(ReplayClip clip) async {
    _detector = Detector(const DetectorConfig(driveOnLeft: false));
    final frames = await clip.load();
    final clock = Stopwatch()..start();
    for (var i = 0; i < frames.length && !_stopped; i++) {
      final due = ReplayClip.step * i;
      final wait = due - clock.elapsed;
      if (wait > Duration.zero) await Future<void>.delayed(wait);
      final frame = await ReplayClip.decode(frames[i], due.inMicroseconds / 1e6);
      if (_stopped) return frame.image.dispose();
      picture?.dispose();
      picture = frame.image;
      here = clip.placeAt(i / frames.length);
      _step(frame.rgb, frame.seconds, replay: true);
    }
    if (_stopped) return;
    _save(_glare.finish(), replay: true);
    finished = true;
    _tell();
  }

  void _step(Uint8List rgb, double seconds, {required bool replay}) {
    final before = decision?.beam ?? Beam.high;
    final now = _detector.next(rgb, seconds);
    decision = now;
    if (now.beam == Beam.dip && before == Beam.high && seconds - _spokeAt > 4) {
      _spokeAt = seconds;
      unawaited(_say('Dip now'));
    }
    _save(_glare.next(now, seconds), replay: replay);
    _tell();
  }

  void _save(GlareEvent? event, {required bool replay}) {
    if (event == null) return;
    glareCount++;
    final place = here;
    if (place == null) return;
    unawaited(
      _outbox.add(
        PendingReport(place.latitude, place.longitude, event.seconds, DateTime.now(), replay),
      ),
    );
  }

  Future<void> _followPlace() async {
    var allowed = await Geolocator.checkPermission();
    if (allowed == LocationPermission.denied) allowed = await Geolocator.requestPermission();
    if (allowed == LocationPermission.denied || allowed == LocationPermission.deniedForever) {
      message = 'Location is off, so glare will not be put on the map.';
      return _tell();
    }
    _positions =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(distanceFilter: 25),
        ).listen(
          (p) {
            here = LatLng(p.latitude, p.longitude);
            unawaited(_lookAhead(here!));
          },
          onError: (_) {
            here = null;
            message = 'Location was lost, so glare will not be put on the map.';
            _tell();
          },
        );
  }

  Future<void> _lookAhead(LatLng at) async {
    final from = _spotsAround;
    if (!_busy && (from == null || const Distance().as(LengthUnit.Meter, from, at) > 5000)) {
      _busy = true;
      try {
        const reach = 0.1;
        _spots = await _client.glare.spots(
          at.latitude - reach,
          at.longitude - reach,
          at.latitude + reach,
          at.longitude + reach,
          days: 30,
        );
        _spotsAround = at;
        await _outbox.flush();
      } catch (_) {
        // No signal. The next fix tries again.
      } finally {
        _busy = false;
      }
    }
    final spot = _watcher.next(at, _spots, DateTime.now());
    if (spot != null) await _say('Glare spot ahead');
  }

  Future<void> _say(String words) async {
    try {
      await _voice.speak(words);
    } catch (_) {
      // The banner still shows it.
    }
  }

  void _tell() {
    if (!_stopped) notifyListeners();
  }

  @override
  void dispose() {
    _stopped = true;
    unawaited(_positions?.cancel());
    unawaited(camera?.dispose());
    unawaited(_voice.stop().catchError((_) => null));
    if (camera != null) unawaited(WakelockPlus.disable());
    picture?.dispose();
    super.dispose();
  }
}

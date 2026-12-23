import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../client.dart';
import '../detector/detector.dart';
import '../drive/drive_session.dart';
import '../drive/replay_clip.dart';
import '../theme.dart';
import 'map_screen.dart';

class DriveScreen extends StatefulWidget {
  const DriveScreen({super.key, this.clip});

  final ReplayClip? clip;

  @override
  State<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends State<DriveScreen> with WidgetsBindingObserver {
  final _session = DriveSession(client, outbox);
  Offset _aim = const Offset(0.5, 0.5);
  bool _running = false, _explain = false;

  bool get _replay => widget.clip != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_begin());
  }

  Future<void> _begin() async {
    if (_replay) {
      _running = true;
      return _session.startReplay(widget.clip!);
    }
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    final saved = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _aim = Offset(saved.getDouble('aimX') ?? 0.5, saved.getDouble('aimY') ?? 0.5);
      _explain = !(saved.getBool('explained') ?? false);
    });
    if (!_explain) await _session.openCamera();
  }

  Future<void> _understood() async {
    setState(() => _explain = false);
    await (await SharedPreferences.getInstance()).setBool('explained', true);
    await _session.openCamera();
  }

  Future<void> _start() async {
    setState(() => _running = true);
    final saved = await SharedPreferences.getInstance();
    await saved.setDouble('aimX', _aim.dx);
    await saved.setDouble('aimY', _aim.dy);
    await _session.startCamera(DetectorConfig(horizon: _aim.dy, vanishX: _aim.dx));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // iOS stops the camera in the background, so end the drive instead of showing a stale answer.
    if (state == AppLifecycleState.paused && !_replay && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!_replay) unawaited(SystemChrome.setPreferredOrientations([]));
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth > box.maxHeight;
            final picture = Center(
              child: AspectRatio(aspectRatio: 16 / 9, child: _picture()),
            );
            final state = _running
                ? _state()
                : _explain
                ? _permissions()
                : _lineUp();
            return Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide) Expanded(flex: 3, child: picture) else picture,
                Expanded(flex: 2, child: state),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _picture() {
    final camera = _session.camera, image = _session.picture;
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        onPanUpdate: _running
            ? null
            : (d) => setState(() {
                _aim = Offset(
                  (d.localPosition.dx / box.maxWidth).clamp(0.2, 0.8),
                  (d.localPosition.dy / box.maxHeight).clamp(0.2, 0.8),
                );
              }),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image != null)
              RawImage(image: image, fit: BoxFit.cover)
            else if (camera != null && camera.value.isInitialized)
              CameraPreview(camera)
            else
              const ColoredBox(color: surface),
            CustomPaint(
              painter: _Marks(_running ? _session.decision : null, _running ? null : _aim),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissions() => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Before you start', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text(
          'Camera: to see oncoming lights. Pictures stay on this phone and are not saved.\n\n'
          'Location: to mark where glare happened, rounded to about 110 metres. '
          'No name or account is sent.',
          style: TextStyle(fontSize: 15, height: 1.4, color: quietInk),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _understood, child: const Text('Continue')),
      ],
    ),
  );

  Widget _lineUp() => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Line up', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(
          _session.message ??
              'Drag the cross to where the road meets the sky. Do this while parked.',
          style: const TextStyle(fontSize: 16, height: 1.4, color: quietInk),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _session.camera == null ? null : _start,
          child: const Text('Start'),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    ),
  );

  Widget _state() {
    if (_session.finished) return _summary();
    final beam = _session.decision?.beam;
    final dip = beam == Beam.dip;
    final front = dip ? ground : ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      color: dip ? amber : ground,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: FittedBox(
                    child: Text(
                      beam?.title ?? 'Starting',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 64,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        color: dip ? ground : beam?.color ?? ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(beam?.reason ?? '', style: TextStyle(fontSize: 20, color: front)),
                if (_session.message != null) ...[
                  const SizedBox(height: 12),
                  Text(_session.message!, style: TextStyle(fontSize: 15, color: front)),
                ],
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  _session.glaring ? 'Glare' : 'Glare marked: ${_session.glareCount}',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: front),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: front,
                  minimumSize: const Size(72, 48),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('End'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    final n = _session.glareCount;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            n == 0 ? 'No glare on this drive' : 'Glare marked $n ${n == 1 ? 'time' : 'times'}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => MapScreen(at: _session.here)),
            ),
            child: const Text('See it on the map'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
        ],
      ),
    );
  }
}

class _Marks extends CustomPainter {
  const _Marks(this.decision, this.aim);

  final Decision? decision;
  final Offset? aim;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final aim = this.aim;
    if (aim != null) {
      pen.color = amber;
      final p = Offset(aim.dx * size.width, aim.dy * size.height);
      canvas
        ..drawLine(Offset(0, p.dy), Offset(size.width, p.dy), pen)
        ..drawLine(p - const Offset(0, 28), p + const Offset(0, 28), pen)
        ..drawCircle(p, 14, pen);
    }
    final sx = size.width / frameWidth, sy = size.height / frameHeight;
    for (final l in decision?.lights ?? const <Light>[]) {
      if (l.kind != LightKind.oncoming && l.kind != LightKind.tail) continue;
      pen.color = l.kind == LightKind.oncoming ? amber : glareRed;
      final box = Rect.fromCenter(
        center: Offset(l.x * sx, l.y * sy),
        width: l.width * sx + 14,
        height: l.height * sy + 14,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(6)), pen);
    }
  }

  @override
  bool shouldRepaint(_Marks old) => old.decision != decision || old.aim != aim;
}

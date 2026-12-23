import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nighteye_client/nighteye_client.dart';

import '../client.dart';
import '../theme.dart';

/// Grey, inverted and dimmed, so only the glare spots have colour.
const _night = ColorFilter.matrix([
  -0.17, -0.57, -0.06, 0, 216, //
  -0.17, -0.57, -0.06, 0, 220, //
  -0.17, -0.57, -0.06, 0, 226, //
  0, 0, 0, 1, 0,
]);
const _mumbai = LatLng(19.13, 72.916);

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.at});

  final LatLng? at;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  List<GlareSpot> _spots = [];
  String? _note = 'Loading';
  Timer? _settle, _retry;
  StreamSubscription<GlareReport>? _live;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _live = client.glare.watch().listen(
      (r) => _load(),
      onError: (_) => _again(),
      onDone: _again,
    );
  }

  void _again() {
    _live?.cancel();
    _retry?.cancel();
    if (mounted) _retry = Timer(const Duration(seconds: 5), _listen);
  }

  void _moved() {
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final view = _map.camera.visibleBounds, mine = ++_asked;
    if (view.north - view.south > 2 || view.east - view.west > 2) {
      setState(() => _note = 'Zoom in to see glare spots');
      return;
    }
    List<GlareSpot>? found;
    try {
      found = await client.glare.spots(view.south, view.west, view.north, view.east, days: 30);
    } catch (_) {
      found = null;
    }
    if (!mounted || mine != _asked) return;
    setState(() {
      _spots = found ?? _spots;
      _note = found == null
          ? 'Could not reach the server. Move the map to try again.'
          : found.isEmpty
          ? 'No glare reported here in the last 30 days'
          : null;
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    _retry?.cancel();
    unawaited(_live?.cancel());
    super.dispose();
  }

  void _show(GlareSpot s) {
    final time = MaterialLocalizations.of(context);
    final seen = s.lastSeen.toLocal();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.reports == 1 ? '1 report' : '${s.reports} reports',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '${s.seconds.toStringAsFixed(1)} seconds of glare in all. Last seen '
              '${time.formatMediumDate(seen)}, ${time.formatTimeOfDay(TimeOfDay.fromDateTime(seen))}.',
              style: const TextStyle(fontSize: 16, height: 1.4, color: quietInk),
            ),
            if (s.replay) ...[
              const SizedBox(height: 8),
              const Text(
                'From a recorded drive, not a live one.',
                style: TextStyle(fontSize: 16, color: quietInk),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Glare map')),
    body: Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: widget.at ?? _mumbai,
            initialZoom: 14,
            maxZoom: 18,
            backgroundColor: ground,
            onMapReady: _load,
            onPositionChanged: (_, _) => _moved(),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'in.ramyaventures.nighteye',
              tileBuilder: (_, tile, _) => ColorFiltered(colorFilter: _night, child: tile),
            ),
            MarkerLayer(
              markers: [
                for (final s in _spots.reversed)
                  Marker(
                    point: LatLng(s.latitude, s.longitude),
                    width: 48,
                    height: 48,
                    child: _Spot(s, () => _show(s)),
                  ),
              ],
            ),
            SimpleAttributionLayer(
              backgroundColor: surface,
              builder: (_) => const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        if (_note != null)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: Text(_note!),
            ),
          ),
      ],
    ),
  );
}

class _Spot extends StatelessWidget {
  const _Spot(this.spot, this.onTap);

  final GlareSpot spot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = 20.0 + 6 * math.min(math.log(spot.reports) / math.ln2, 4);
    return Semantics(
      button: true,
      label: '${spot.reports} glare reports',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: spot.replay ? surface : amber,
              border: Border.all(color: amber, width: 2),
            ),
            child: Text(
              '${spot.reports}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: spot.replay ? amber : ground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

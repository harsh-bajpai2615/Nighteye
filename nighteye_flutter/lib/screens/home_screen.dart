import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../drive/replay_clip.dart';
import '../theme.dart';
import 'drive_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static bool get _hasCamera => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Text('nighteye', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text(
                  'Put the phone on the dashboard. It tells you when to dip your high beam, '
                  'and marks where oncoming lights dazzled you.',
                  style: TextStyle(fontSize: 17, height: 1.45, color: quietInk),
                ),
                const SizedBox(height: 32),
                if (_hasCamera) ...[
                  FilledButton(
                    onPressed: () => open(const DriveScreen()),
                    child: const Text('Start driving'),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: surface, foregroundColor: ink),
                  onPressed: () => open(const MapScreen()),
                  child: const Text('Glare map'),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Recorded drives',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                if (!_hasCamera) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'The camera part runs in the iPhone app. These play the same detector on video.',
                    style: TextStyle(color: quietInk),
                  ),
                ],
                const SizedBox(height: 8),
                for (final clip in replayClips)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(clip.title),
                    subtitle: Text(clip.detail, style: const TextStyle(color: quietInk)),
                    trailing: const Icon(Icons.play_arrow_rounded),
                    onTap: () => open(DriveScreen(clip: clip)),
                  ),
                const SizedBox(height: 16),
                const Text(
                  'Video: Beers Historic Drives by Robert Lee Beers III, CC BY 4.0, resized.',
                  style: TextStyle(fontSize: 13, color: quietInk),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

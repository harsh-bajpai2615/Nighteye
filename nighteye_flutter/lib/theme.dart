import 'package:flutter/material.dart';

import 'detector/detector.dart';

const ground = Color(0xFF0B0E12);
const surface = Color(0xFF161B21);
const ink = Color(0xFFF2F4F6);
const quietInk = Color(0xFFA3ADB8);
const amber = Color(0xFFFFB020);
const glareRed = Color(0xFFFF5D4A);

final nightTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: ground,
  colorScheme: const ColorScheme.dark(primary: amber, onPrimary: ground, surface: surface),
  appBarTheme: const AppBarTheme(backgroundColor: ground, elevation: 0, centerTitle: false),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
  ),
);

/// Same colours as the lamps on a dashboard: blue for high beam, green for low.
extension BeamLook on Beam {
  Color get color => switch (this) {
    Beam.high => const Color(0xFF4C9DFF),
    Beam.dip => amber,
    Beam.lit => const Color(0xFF45C486),
  };

  String get title => switch (this) {
    Beam.high => 'High beam',
    Beam.dip => 'Dip now',
    Beam.lit => 'Low beam',
  };

  String get reason => switch (this) {
    Beam.high => 'No vehicle lights seen',
    Beam.dip => 'Vehicle ahead',
    Beam.lit => 'Road is lit',
  };
}

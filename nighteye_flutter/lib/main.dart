import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const NighteyeApp());
}

class NighteyeApp extends StatelessWidget {
  const NighteyeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'nighteye',
    debugShowCheckedModeBanner: false,
    theme: nightTheme,
    home: const HomeScreen(),
  );
}

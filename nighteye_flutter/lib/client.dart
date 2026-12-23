import 'dart:async';

import 'package:nighteye_client/nighteye_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'glare/outbox.dart';

late final Client client;
late final Outbox outbox;

/// On a phone, pass the computer's address:
/// `flutter run --dart-define=SERVER_URL=http://192.168.1.5:8080/`
Future<void> initializeClient() async {
  client = Client(await getServerUrl())..connectivityMonitor = FlutterConnectivityMonitor();
  outbox = Outbox.to(client);
  unawaited(outbox.flush());
}

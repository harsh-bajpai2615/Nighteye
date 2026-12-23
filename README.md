# nighteye

LightHouse x Serverpod, challenge 02 (Superpowers in Your Pocket), Team Vagabonds.

Live: https://nighteye.serverpod.space

A phone on the dashboard watches the road at night. It says "Dip now" when another vehicle's lights appear, and when oncoming
lights dazzle you it marks the place on a map that every driver shares. Next time someone drives towards a place with three or
more reports, their phone says "Glare spot ahead".

## Two sensors

- **Camera.** Ten times a second a frame is shrunk to 640 x 360 and searched for lamps. No trained model, no network: about 150
  lines of Dart in `nighteye_flutter/lib/detector/detector.dart`. Pictures never leave the phone and are never saved.
- **GPS.** Used to place glare on the map, rounded on the phone to a grid of about 110 metres.

## What Serverpod does

| Part | Use |
|---|---|
| `glare.report` | saves an event in PostgreSQL. Safe to send twice, and accepts reports up to 7 days late |
| `glare.spots` | adds up the reports in a map view |
| `glare.watch` | streams new reports, so an open map changes by itself |

Reports wait on the phone when there is no signal and are sent later. No account, name or device id is asked for or stored.

## Run it

```
cd nighteye_server
serverpod start
```

The web app has the glare map and two recorded drives that go through the same detector. For the camera, run on an iPhone on the same Wi-Fi:

```
cd nighteye_flutter
flutter run --release --dart-define=SERVER_URL=http://<computer address>:8080/
```

Deploy: `serverpod cloud deploy` in `nighteye_server`.

Tests: `dart test` in `nighteye_server`, `flutter test` in `nighteye_flutter`.

## How far it has been tested

- The detector was written in Python first and scored on 40 held-out clips of night driving (20 minutes, South Carolina). It was on
  low beam for all 38 oncoming vehicles before they passed. On empty road it dipped wrongly for 36 of 326 seconds, mostly at reflective signs.
- The Dart version gives the same beam and the same number of lights as the Python one on 840 of 840 frames.
- Glare means an oncoming light that covers more than 250 of the 230,400 pixels. That number comes from those clips and has not been set on Indian roads.
- A camera sees brightness. It cannot prove that the other driver was on high beam.
- Android is not built or tested.

It is a driving aid under test. The driver decides.

## Credits

Video: Beers Historic Drives by Robert Lee Beers III, CC BY 4.0, scaled to 640 x 360 and cut to ten frames a second.
Map: OpenStreetMap contributors, through flutter_map.

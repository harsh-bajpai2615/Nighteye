/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _is;

/// Every report in one grid square, added up.
abstract class GlareSpot implements _is.SerializableModel, _is.ProtocolSerialization {
  GlareSpot._({
    required this.latitude,
    required this.longitude,
    required this.reports,
    required this.seconds,
    required this.lastSeen,
    required this.replay,
  });

  factory GlareSpot({
    required double latitude,
    required double longitude,
    required int reports,
    required double seconds,
    required DateTime lastSeen,
    required bool replay,
  }) = _GlareSpotImpl;

  factory GlareSpot.fromJson(Map<String, dynamic> jsonSerialization) {
    return GlareSpot(
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      reports: jsonSerialization['reports'] as int,
      seconds: (jsonSerialization['seconds'] as num).toDouble(),
      lastSeen: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastSeen'],
      ),
      replay: _is.BoolJsonExtension.fromJson(jsonSerialization['replay']),
    );
  }

  double latitude;

  double longitude;

  int reports;

  double seconds;

  DateTime lastSeen;

  bool replay;

  /// Returns a shallow copy of this [GlareSpot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GlareSpot copyWith({
    double? latitude,
    double? longitude,
    int? reports,
    double? seconds,
    DateTime? lastSeen,
    bool? replay,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GlareSpot',
      'latitude': latitude,
      'longitude': longitude,
      'reports': reports,
      'seconds': seconds,
      'lastSeen': lastSeen.toJson(),
      'replay': replay,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GlareSpot',
      'latitude': latitude,
      'longitude': longitude,
      'reports': reports,
      'seconds': seconds,
      'lastSeen': lastSeen.toJson(),
      'replay': replay,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _GlareSpotImpl extends GlareSpot {
  _GlareSpotImpl({
    required double latitude,
    required double longitude,
    required int reports,
    required double seconds,
    required DateTime lastSeen,
    required bool replay,
  }) : super._(
         latitude: latitude,
         longitude: longitude,
         reports: reports,
         seconds: seconds,
         lastSeen: lastSeen,
         replay: replay,
       );

  /// Returns a shallow copy of this [GlareSpot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GlareSpot copyWith({
    double? latitude,
    double? longitude,
    int? reports,
    double? seconds,
    DateTime? lastSeen,
    bool? replay,
  }) {
    return GlareSpot(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      reports: reports ?? this.reports,
      seconds: seconds ?? this.seconds,
      lastSeen: lastSeen ?? this.lastSeen,
      replay: replay ?? this.replay,
    );
  }
}

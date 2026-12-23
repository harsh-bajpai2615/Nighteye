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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// One oncoming high beam, placed on a grid of about 110 metres.
abstract class GlareReport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  GlareReport._({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.seconds,
    required this.seenAt,
    required this.replay,
  });

  factory GlareReport({
    int? id,
    required double latitude,
    required double longitude,
    required double seconds,
    required DateTime seenAt,
    required bool replay,
  }) = _GlareReportImpl;

  factory GlareReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return GlareReport(
      id: jsonSerialization['id'] as int?,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      seconds: (jsonSerialization['seconds'] as num).toDouble(),
      seenAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['seenAt']),
      replay: _isc.BoolJsonExtension.fromJson(jsonSerialization['replay']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  double latitude;

  double longitude;

  /// How long the glare lasted.
  double seconds;

  /// Set by the server.
  DateTime seenAt;

  /// True when it came from a recorded clip rather than a drive.
  bool replay;

  /// Returns a shallow copy of this [GlareReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  GlareReport copyWith({
    int? id,
    double? latitude,
    double? longitude,
    double? seconds,
    DateTime? seenAt,
    bool? replay,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GlareReport',
      if (id != null) 'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'seconds': seconds,
      'seenAt': seenAt.toJson(),
      'replay': replay,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GlareReport',
      if (id != null) 'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'seconds': seconds,
      'seenAt': seenAt.toJson(),
      'replay': replay,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GlareReportImpl extends GlareReport {
  _GlareReportImpl({
    int? id,
    required double latitude,
    required double longitude,
    required double seconds,
    required DateTime seenAt,
    required bool replay,
  }) : super._(
         id: id,
         latitude: latitude,
         longitude: longitude,
         seconds: seconds,
         seenAt: seenAt,
         replay: replay,
       );

  /// Returns a shallow copy of this [GlareReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  GlareReport copyWith({
    Object? id = _Undefined,
    double? latitude,
    double? longitude,
    double? seconds,
    DateTime? seenAt,
    bool? replay,
  }) {
    return GlareReport(
      id: id is int? ? id : this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      seconds: seconds ?? this.seconds,
      seenAt: seenAt ?? this.seenAt,
      replay: replay ?? this.replay,
    );
  }
}

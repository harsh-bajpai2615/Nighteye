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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:nighteye_client/src/protocol/glare/glare_report.dart'
    as _iwriq42e;
import 'package:nighteye_client/src/protocol/glare/glare_spot.dart'
    as _ilrqvbhz;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// {@category Endpoint}
class EndpointGlare extends _isc.EndpointRef {
  EndpointGlare(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'glare';

  /// Saves one glare event and sends it to every open map.
  /// Takes no name, account or device id. Phones without signal send later, so
  /// [seenAt] comes from the phone and sending the same event twice is harmless.
  _ida.Future<_iwriq42e.GlareReport> report(
    double latitude,
    double longitude,
    double seconds,
    DateTime seenAt, {
    required bool replay,
  }) => caller.callServerEndpoint<_iwriq42e.GlareReport>(
    'glare',
    'report',
    {
      'latitude': latitude,
      'longitude': longitude,
      'seconds': seconds,
      'seenAt': seenAt,
      'replay': replay,
    },
  );

  /// Glare spots inside a map view, worst first.
  _ida.Future<List<_ilrqvbhz.GlareSpot>> spots(
    double south,
    double west,
    double north,
    double east, {
    required int days,
  }) => caller.callServerEndpoint<List<_ilrqvbhz.GlareSpot>>(
    'glare',
    'spots',
    {
      'south': south,
      'west': west,
      'north': north,
      'east': east,
      'days': days,
    },
  );

  /// New reports as they arrive.
  _ida.Stream<_iwriq42e.GlareReport> watch() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_iwriq42e.GlareReport>,
        _iwriq42e.GlareReport
      >(
        'glare',
        'watch',
        {},
        {},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointGlare glare = EndpointGlare(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'glare': glare};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}

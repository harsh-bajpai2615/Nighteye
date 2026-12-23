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
import '../glare/glare_endpoint.dart' as _isjmy2sm;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'glare': _isjmy2sm.GlareEndpoint()
        ..initialize(
          server,
          'glare',
          null,
        ),
    };
    connectors['glare'] = _is.EndpointConnector(
      name: 'glare',
      endpoint: endpoints['glare']!,
      methodConnectors: {
        'report': _is.MethodConnector(
          name: 'report',
          params: {
            'latitude': _is.ParameterDescription(
              name: 'latitude',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'longitude': _is.ParameterDescription(
              name: 'longitude',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'seconds': _is.ParameterDescription(
              name: 'seconds',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'seenAt': _is.ParameterDescription(
              name: 'seenAt',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'replay': _is.ParameterDescription(
              name: 'replay',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['glare'] as _isjmy2sm.GlareEndpoint).report(
                session,
                params['latitude'],
                params['longitude'],
                params['seconds'],
                params['seenAt'],
                replay: params['replay'],
              ),
        ),
        'spots': _is.MethodConnector(
          name: 'spots',
          params: {
            'south': _is.ParameterDescription(
              name: 'south',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'west': _is.ParameterDescription(
              name: 'west',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'north': _is.ParameterDescription(
              name: 'north',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'east': _is.ParameterDescription(
              name: 'east',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'days': _is.ParameterDescription(
              name: 'days',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['glare'] as _isjmy2sm.GlareEndpoint).spots(
                session,
                params['south'],
                params['west'],
                params['north'],
                params['east'],
                days: params['days'],
              ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['glare'] as _isjmy2sm.GlareEndpoint).watch(
                session,
              ),
        ),
      },
    );
  }
}

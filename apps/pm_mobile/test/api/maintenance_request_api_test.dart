import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:rentloop_manager/src/api/maintenance_request_api.dart';
import 'package:rentloop_manager/src/lib/secure_storage.dart';
import 'package:rentloop_manager/src/lib/token_manager.dart';

/// Captures the request path instead of hitting the network.
///
/// `AbstractApi.execute` is the single choke point every call goes through, so
/// overriding it here needs no production seam and no HTTP mocking.
class _RecordingApi extends MaintenanceRequestApi {
  _RecordingApi() : super(tokenManager: TokenManager(SecureStorage()));

  final List<String> paths = [];
  void Function(String method, Map<String, dynamic>? body)? onExecute;
  Map<String, dynamic> nextBody = {
    'data': {'rows': <dynamic>[]},
  };

  @override
  Future<http.Response> execute({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    bool authRequired = true,
  }) async {
    paths.add(path);
    onExecute?.call(method, body);
    return http.Response(jsonEncode(nextBody), 200);
  }
}

const _args = (clientId: 'c1', propertyId: 'p1', requestId: 'r1');

void main() {
  // Relations are only serialized when explicitly requested, so a missing
  // populate does not fail loudly — it silently returns nulls and the UI
  // renders "Unknown". These pin the populate paths the web portal sends.
  group('detail sub-resource populate', () {
    test('activity logs request the performer relations', () async {
      final api = _RecordingApi();
      await api.getActivityLogs(
        clientId: _args.clientId,
        propertyId: _args.propertyId,
        requestId: _args.requestId,
      );

      expect(
        api.paths.single,
        contains(
          'populate=PerformedByClientUser,PerformedByClientUser.User,'
          'PerformedByTenant',
        ),
      );
    });

    test('comments request the author relations', () async {
      final api = _RecordingApi();
      await api.getComments(
        clientId: _args.clientId,
        propertyId: _args.propertyId,
        requestId: _args.requestId,
      );

      expect(
        api.paths.single,
        contains('populate=CreatedByClientUser,CreatedByClientUser.User'),
      );
    });

    test('financials request no relations', () async {
      final api = _RecordingApi();
      await api.getFinancials(
        clientId: _args.clientId,
        propertyId: _args.propertyId,
        requestId: _args.requestId,
      );

      // Deliberate: the tab renders description, settlement, status and
      // amount, all of which the line carries itself, so populating the
      // charge or expense behind it would be dead payload.
      expect(api.paths.single, isNot(contains('populate=')));
    });

    test('financials hits the financials sub-resource, not expenses', () async {
      final api = _RecordingApi();
      await api.getFinancials(
        clientId: _args.clientId,
        propertyId: _args.propertyId,
        requestId: _args.requestId,
      );

      expect(api.paths.single, contains('/financials?'));
      expect(api.paths.single, isNot(contains('/expenses')));
    });

    test(
      'the single request populates assets, assignees and creators',
      () async {
        final api = _RecordingApi()
          ..nextBody = {
            'data': {
              'id': 'r1',
              'code': 'ABC',
              'title': 'T',
              'category': 'OTHER',
              'priority': 'LOW',
              'status': 'NEW',
              'property_id': 'p1',
            },
          };
        await api.getMaintenanceRequest(
          clientId: _args.clientId,
          propertyId: _args.propertyId,
          requestId: _args.requestId,
        );

        final path = api.paths.single;
        for (final relation in [
          'Assets',
          'Assets.Unit',
          'Assets.PropertyBlock',
          'AssignedWorker.User',
          'AssignedManager.User',
          'CreatedByTenant',
          'CreatedByClientUser.User',
        ]) {
          expect(
            path,
            contains(relation),
            reason: 'missing populate=$relation',
          );
        }
      },
    );
  });

  test('createMaintenanceRequest posts the web body', () async {
    String? method;
    Map<String, dynamic>? sent;
    final api = _RecordingApi()
      ..nextBody = {
        'data': [
          {
            'id': 'r1',
            'code': 'ABC',
            'title': 'Leaking tap',
            'category': 'PLUMBING',
            'priority': 'HIGH',
            'status': 'NEW',
            'property_id': 'p1',
          },
        ],
      }
      ..onExecute = (m, body) {
        method = m;
        sent = body;
      };

    final created = await api.createMaintenanceRequest(
      clientId: 'c1',
      propertyId: 'p1',
      unitIds: ['u1'],
      blockIds: [],
      title: 'Leaking tap',
      description: 'Kitchen',
      priority: 'HIGH',
      category: 'PLUMBING',
      visibility: 'TENANT_VISIBLE',
      attachments: ['https://r2/x.jpg'],
    );

    expect(method, 'POST');
    expect(
      api.paths.single,
      '/api/v1/admin/clients/c1/properties/p1/maintenance-requests',
    );
    expect(sent, {
      'unit_ids': ['u1'],
      'block_ids': [],
      'create_separate_requests': false,
      'title': 'Leaking tap',
      'description': 'Kitchen',
      'priority': 'HIGH',
      'category': 'PLUMBING',
      'visibility': 'TENANT_VISIBLE',
      'attachments': ['https://r2/x.jpg'],
    });
    expect(created.single.id, 'r1');
  });

  test('createComment posts the content to the comments path', () async {
    final api = _RecordingApi();
    String? method;
    Map<String, dynamic>? body;
    api.onExecute = (m, b) {
      method = m;
      body = b;
    };

    await api.createComment(
      clientId: _args.clientId,
      propertyId: _args.propertyId,
      requestId: _args.requestId,
      content: 'Plumber booked for Monday',
    );

    expect(method, 'POST');
    expect(
      api.paths.single,
      '/api/v1/admin/clients/c1/properties/p1/maintenance-requests/r1/comments',
    );
    expect(body, {'content': 'Plumber booked for Monday'});
  });
}

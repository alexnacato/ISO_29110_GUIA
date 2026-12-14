import 'dart:convert';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test(
    'administra norma, apartado e ítem de forma versionada y protegida',
    () async {
      final store = EvaluationStore.inMemory();
      try {
        await store.auth.createInitialAdmin(
          username: 'admin',
          displayName: 'Admin',
          password: 'clave-segura-pruebas',
        );
        final admin = (await store.auth.login(
          'admin',
          'clave-segura-pruebas',
        ))!;
        await store.auth.createUser(
          adminToken: admin.token,
          username: 'eval',
          displayName: 'Eval',
          password: 'otra-clave-segura',
          role: UserRole.evaluator,
        );
        final evaluator = (await store.auth.login(
          'eval',
          'otra-clave-segura',
        ))!;
        final app = createServerApp(store);
        expect((await app(_request('GET', login: evaluator))).statusCode, 403);
        expect(
          (await app(_request('POST', login: admin, body: _draft))).statusCode,
          403,
        );
        expect(
          (await app(
            _request(
              'POST',
              login: admin,
              csrf: true,
              body: {..._draft, 'version': 'v2'},
            ),
          )).statusCode,
          400,
        );
        expect(
          (await app(
            _request(
              'POST',
              login: admin,
              csrf: true,
              body: {
                ..._draft,
                'version': 'preliminar-admin-invalid-url',
                'items': [
                  {
                    ...(((_draft['items'] as List).single)
                        as Map<String, Object>),
                    'sourceUrl': 'javascript:alert(1)',
                  },
                ],
              },
            ),
          )).statusCode,
          400,
        );

        final response = await app(
          _request('POST', login: admin, csrf: true, body: _draft),
        );
        expect(response.statusCode, 201);
        final result =
            jsonDecode(await response.readAsString()) as Map<String, dynamic>;
        expect(result['reviewStatus'], 'preliminary');
        final listing = await app(_request('GET', login: admin));
        final versions =
            (jsonDecode(await listing.readAsString())
                    as Map<String, dynamic>)['versions']
                as List;
        final created = versions.cast<Map<String, dynamic>>().singleWhere(
          (value) => value['id'] == result['id'],
        );
        expect(created['reviewedAt'], isNull);
        expect(created['sections'].single['section'], 'Planificación');
        expect(created['sections'].single['source'], contains('ISO/IEC'));
        expect(
          created['sections'].single['sourceUrl'],
          'https://www.iso.org/standard/82669.html',
        );

        final organization = store.createOrganization(
          name: 'VSE de prueba',
          peopleCount: 4,
          targetProfile: 'Básico',
        );
        final evaluation = store.createEvaluation(
          organizationId: organization.id,
          checklistVersionId: result['id'] as int,
          evaluator: 'Admin',
        );
        expect(evaluation.partCode, 'ISO/IEC 29110-99');
        expect(evaluation.listVersion, startsWith('preliminar-admin-'));
        final itemResponse = await app(
          _request(
            'GET',
            path: '/api/evaluations/${evaluation.id}/items',
            login: admin,
          ),
        );
        final itemData = jsonDecode(
          await itemResponse.readAsString(),
        ) as Map<String, dynamic>;
        expect(itemResponse.statusCode, 200);
        expect((itemData['items'] as List).single['criteria'], {
          'C': 'El plan incluye el alcance y tiene aprobación.',
        });
        expect(
          (itemData['items'] as List).single['sourceUrl'],
          'https://www.iso.org/standard/82669.html',
        );
      } finally {
        store.close();
      }
    },
  );
}

final _draft = <String, Object>{
  'partCode': 'ISO/IEC 29110-99',
  'version': 'preliminar-admin-20261211-001',
  'items': [
    {
      'code': '99-1',
      'section': 'Planificación',
      'question': '¿Existe un plan?',
      'expectedEvidence': 'Plan aprobado',
      'responsibleRole': 'GP',
      'source': 'ISO/IEC 29110, referencia para cotejar',
      'sourceUrl': 'https://www.iso.org/standard/82669.html',
      'criteria': {'C': 'El plan incluye el alcance y tiene aprobación.'},
    },
  ],
};

Request _request(
  String method, {
  String path = '/api/admin/catalog',
  LoginResult? login,
  bool csrf = false,
  Map<String, Object>? body,
}) => Request(
  method,
  Uri.parse('http://localhost$path'),
  headers: {
    if (login != null) 'cookie': 'iso29110_session=${login.token}',
    if (login != null && csrf) 'x-csrf-token': login.csrfToken,
  },
  body: body == null ? null : jsonEncode(body),
);

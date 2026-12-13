import 'dart:convert';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_api.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test(
    'solo roles de escritura crean; consultor consulta datos guardados',
    () async {
      final store = EvaluationStore.inMemory();
      try {
        await store.auth.createInitialAdmin(
          username: 'admin',
          displayName: 'Alexander',
          password: 'clave-de-prueba-segura',
        );
        final admin = (await store.auth.login(
          'admin',
          'clave-de-prueba-segura',
        ))!;
        await store.auth.createUser(
          adminToken: admin.token,
          username: 'consulta',
          displayName: 'Consultor',
          password: 'otra-clave-de-prueba',
          role: UserRole.consultant,
        );
        final consultant = (await store.auth.login(
          'consulta',
          'otra-clave-de-prueba',
        ))!;
        final handler = EvaluationApi(store).handler;
        final checklistId = store.registerReviewedChecklist(
          partCode: '29110-5-1-2',
          version: 'solo-prueba',
          reviewedAt: DateTime.utc(2026, 12, 6),
          items: const [
            ChecklistItemDraft(
              code: 'prueba-01',
              process: 'GP',
              question: 'Pregunta de prueba',
              expectedEvidence: 'Evidencia de prueba',
              responsibleRole: 'GP',
              source: 'Dato de prueba, no contenido aprobado',
            ),
          ],
        );

        final unauthenticated = await handler(
          _request('POST', '/api/organizations', body: {'name': 'Equipo'}),
        );
        expect(unauthenticated.statusCode, 401);

        final missingCsrf = await handler(
          _request(
            'POST',
            '/api/organizations',
            login: admin,
            body: {'name': 'Equipo'},
          ),
        );
        expect(missingCsrf.statusCode, 403);

        final consultantWrite = await handler(
          _request(
            'POST',
            '/api/organizations',
            login: consultant,
            csrf: true,
            body: {'name': 'Equipo'},
          ),
        );
        expect(consultantWrite.statusCode, 403);

        final created = await handler(
          _request(
            'POST',
            '/api/organizations',
            login: admin,
            csrf: true,
            body: {
              'name': 'Equipo',
              'peopleCount': 4,
              'targetProfile': 'Básico',
            },
          ),
        );
        expect(created.statusCode, 201);
        final organizationId = (jsonDecode(
          await created.readAsString(),
        ) as Map<String, dynamic>)['id'];

        final organizations = await handler(
          _request('GET', '/api/organizations', login: consultant),
        );
        expect(organizations.statusCode, 200);
        final organizationRows =
            (jsonDecode(await organizations.readAsString())
                    as Map<String, dynamic>)['organizations']
                as List<dynamic>;
        expect(organizationRows.single['id'], organizationId);

        final checklists = await handler(
          _request('GET', '/api/checklists/reviewed', login: consultant),
        );
        expect(checklists.statusCode, 200);
        final checklistRows =
            (jsonDecode(await checklists.readAsString())
                    as Map<String, dynamic>)['checklists']
                as List<dynamic>;
        expect(checklistRows.single['id'], checklistId);
        expect(checklistRows.single['itemCount'], 1);

        final evaluation = await handler(
          _request(
            'POST',
            '/api/organizations/$organizationId/evaluations',
            login: admin,
            csrf: true,
            body: {'checklistVersionId': checklistId},
          ),
        );
        expect(evaluation.statusCode, 201);
        final data =
            jsonDecode(await evaluation.readAsString()) as Map<String, dynamic>;
        expect(data['evaluator'], 'Alexander');
        expect(data['partCode'], '29110-5-1-2');

        final latestId = store.registerReviewedChecklist(
          partCode: '29110-5-1-2',
          version: 'preliminar-nueva',
          reviewedAt: null,
          items: const [
            ChecklistItemDraft(
              code: 'nueva-01',
              process: 'GP',
              question: '¿Lista nueva?',
              expectedEvidence: 'Evidencia nueva',
              responsibleRole: 'GP',
              source: 'Fuente de prueba',
            ),
          ],
        );
        final currentResponse = await handler(
          _request('GET', '/api/checklists/reviewed', login: consultant),
        );
        final currentRows =
            (jsonDecode(await currentResponse.readAsString())
                    as Map<String, dynamic>)['checklists']
                as List<dynamic>;
        expect(currentRows, hasLength(2));
        expect(currentRows.first['id'], checklistId);
        expect(currentRows.first['preferred'], isTrue);
        expect(currentRows.last['id'], latestId);
        expect(currentRows.last['preferred'], isFalse);
        final reviewedAttempt = await handler(
          _request(
            'POST',
            '/api/organizations/$organizationId/evaluations',
            login: admin,
            csrf: true,
            body: {'checklistVersionId': checklistId},
          ),
        );
        expect(reviewedAttempt.statusCode, 201);
        final draftAttempt = await handler(
          _request(
            'POST',
            '/api/organizations/$organizationId/evaluations',
            login: admin,
            csrf: true,
            body: {'checklistVersionId': latestId},
          ),
        );
        expect(draftAttempt.statusCode, 201);
        final previousEvaluation = await handler(
          _request('GET', '/api/evaluations/${data['id']}', login: consultant),
        );
        expect(previousEvaluation.statusCode, 200);

        final finalizePath = '/api/evaluations/${data['id']}/finalize';
        expect(
          (await handler(
            _request('POST', finalizePath, login: consultant, csrf: true),
          )).statusCode,
          403,
        );
        expect(
          (await handler(_request('POST', finalizePath, login: admin)))
              .statusCode,
          403,
        );
        final finalized = await handler(
          _request('POST', finalizePath, login: admin, csrf: true),
        );
        expect(finalized.statusCode, 200);
        final finalizedData =
            jsonDecode(await finalized.readAsString()) as Map<String, dynamic>;
        expect(finalizedData['status'], 'finalized');
        expect(finalizedData['scorePercent'], 0);
        expect(finalizedData['finalizedAt'], isNotNull);
        expect(
          (await handler(
            _request('POST', finalizePath, login: admin, csrf: true),
          )).statusCode,
          409,
        );

        final read = await handler(
          _request(
            'GET',
            '/api/organizations/$organizationId/evaluations',
            login: consultant,
          ),
        );
        expect(read.statusCode, 200);
        final list =
            jsonDecode(await read.readAsString()) as Map<String, dynamic>;
        expect(list['evaluations'], hasLength(3));
      } finally {
        store.close();
      }
    },
  );
}

Request _request(
  String method,
  String path, {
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

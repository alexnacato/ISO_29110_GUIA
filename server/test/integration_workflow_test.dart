import 'dart:convert';
import 'dart:typed_data';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/initial_checklists.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('recorre organización, respuestas, tablero, cierre y reporte', () async {
    final store = EvaluationStore.inMemory();
    try {
      installInitialChecklists(store);
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Eva',
        password: 'clave-de-prueba-segura',
      );
      final login = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      await store.auth.createUser(
        adminToken: login.token,
        username: 'consultor',
        displayName: 'Consulta',
        password: 'otra-clave-de-prueba',
        role: UserRole.consultant,
      );
      final consultant = (await store.auth.login(
        'consultor',
        'otra-clave-de-prueba',
      ))!;
      final app = createServerApp(store);
      Future<Response> call(
        String method,
        String path, [
        Map<String, Object>? body,
      ]) async => app(
        Request(
          method,
          Uri.parse('http://localhost$path'),
          headers: {
            'cookie': 'iso29110_session=${login.token}',
            'x-csrf-token': login.csrfToken,
          },
          body: body == null ? null : jsonEncode(body),
        ),
      );
      Future<Map<String, dynamic>> object(Response response) async =>
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;

      final organization = await call('POST', '/api/organizations', {
        'name': 'Organización de prueba',
        'peopleCount': 3,
        'targetProfile': 'Básico',
      });
      expect(organization.statusCode, 201);
      final orgId = (await object(organization))['id'];
      final checklists = await object(
        await call('GET', '/api/checklists/reviewed'),
      );
      final list = (checklists['checklists'] as List).firstWhere(
        (entry) => entry['partCode'] == '29110-3-1',
      );
      final created = await call(
        'POST',
        '/api/organizations/$orgId/evaluations',
        {'checklistVersionId': list['id'] as int},
      );
      expect(created.statusCode, 201);
      final evalId = (await object(created))['id'];
      final items =
          (await object(
                await call('GET', '/api/evaluations/$evalId/items'),
              ))['items']
              as List;
      expect(items, hasLength(6));
      final itemId = items.first['id'];
      final saved = await call(
        'PUT',
        '/api/evaluations/$evalId/answers/$itemId',
        {
          'value': 'P',
          'responsible': 'Eva',
          'observedAt': '2026-12-10T12:00:00Z',
          'observation': 'Revisión',
          'improvementAction': 'Completar plan',
          'evidenceUrl': 'https://example.org/plan',
        },
      );
      expect(saved.statusCode, 200);
      final upload = await call(
        'POST',
        '/api/evaluations/$evalId/answers/$itemId/attachments',
        {
          'filename': 'evidencia.pdf',
          'description': 'Documento de prueba',
          'contentBase64': base64Encode(utf8.encode('Evidencia de prueba')),
        },
      );
      expect(upload.statusCode, 201);
      final attachmentId = (await object(upload))['id'];
      final listed = await object(
        await call(
          'GET',
          '/api/evaluations/$evalId/answers/$itemId/attachments',
        ),
      );
      expect(listed['attachments'].single['filename'], 'evidencia.pdf');
      expect(
        listed['attachments'].single['description'],
        'Documento de prueba',
      );
      final limitFile = await call(
        'POST',
        '/api/evaluations/$evalId/answers/$itemId/attachments',
        {
          'filename': 'limite.pdf',
          'description': 'Límite permitido',
          'contentBase64': base64Encode(Uint8List(10 * 1024 * 1024)),
        },
      );
      expect(limitFile.statusCode, 201);
      final limitId = (await object(limitFile))['id'];
      expect(
        (await call(
          'DELETE',
          '/api/evaluations/$evalId/answers/$itemId/attachments/$limitId',
        )).statusCode,
        200,
      );
      final oversize = await call(
        'POST',
        '/api/evaluations/$evalId/answers/$itemId/attachments',
        {
          'filename': 'exceso.pdf',
          'description': 'Excede límite',
          'contentBase64': base64Encode(Uint8List(10 * 1024 * 1024 + 1)),
        },
      );
      expect(oversize.statusCode, 413);
      final noCsrf = await app(
        Request(
          'POST',
          Uri.parse(
            'http://localhost/api/evaluations/$evalId/answers/$itemId/attachments',
          ),
          headers: {'cookie': 'iso29110_session=${login.token}'},
          body: '{}',
        ),
      );
      expect(noCsrf.statusCode, 403);
      final deniedConsultant = await app(
        Request(
          'POST',
          Uri.parse(
            'http://localhost/api/evaluations/$evalId/answers/$itemId/attachments',
          ),
          headers: {
            'cookie': 'iso29110_session=${consultant.token}',
            'x-csrf-token': consultant.csrfToken,
          },
          body: '{}',
        ),
      );
      expect(deniedConsultant.statusCode, 403);
      final invalid = await call(
        'POST',
        '/api/evaluations/$evalId/answers/$itemId/attachments',
        {
          'filename': '../inseguro.exe',
          'contentBase64': base64Encode(utf8.encode('x')),
        },
      );
      expect(invalid.statusCode, 400);
      final download = await call(
        'GET',
        '/api/evaluations/$evalId/answers/$itemId/attachments/$attachmentId',
      );
      expect(download.statusCode, 200);
      expect(download.headers['content-disposition'], contains('.pdf'));
      expect(await download.readAsString(), 'Evidencia de prueba');
      final linksPath = '/api/evaluations/$evalId/answers/$itemId/links';
      final firstLink = await call('POST', linksPath, {
        'url': 'https://example.org/acta',
        'description': 'Acta aprobada',
      });
      final secondLink = await call('POST', linksPath, {
        'url': 'https://example.org/plan',
        'description': 'Plan vigente',
      });
      expect(firstLink.statusCode, 201);
      expect(secondLink.statusCode, 201);
      final linkId = (await object(firstLink))['id'];
      final remainingLinkId = (await object(secondLink))['id'];
      expect(
        (await object(await call('GET', linksPath)))['links'],
        hasLength(2),
      );
      expect((await call('DELETE', '$linksPath/$linkId')).statusCode, 200);
      expect(
        (await object(await call('GET', linksPath)))['links'],
        hasLength(1),
      );
      expect(
        (await call('POST', linksPath, {
          'url': 'javascript:alert(1)',
          'description': 'No válido',
        })).statusCode,
        400,
      );
      final unauthorized = await app(
        Request(
          'GET',
          Uri.parse(
            'http://localhost/api/evaluations/$evalId/answers/$itemId/attachments/$attachmentId',
          ),
        ),
      );
      expect(unauthorized.statusCode, 401);
      expect(
        (await call(
          'GET',
          '/api/evaluations/$evalId/answers/999999/attachments/$attachmentId',
        )).statusCode,
        404,
      );
      final dashboard = await object(
        await call('GET', '/api/organizations/$orgId/score'),
      );
      expect(
        dashboard['gapDetails'].single['improvementAction'],
        'Completar plan',
      );
      expect(dashboard['averagePercent'], closeTo(100 / 12, 0.0001));
      final csv = await (await call(
        'GET',
        '/api/evaluations/$evalId/report.csv',
      )).readAsString();
      expect(csv, contains('Completar plan'));
      final conforming = await call(
        'PUT',
        '/api/evaluations/$evalId/answers/$itemId',
        {
          'value': 'C',
          'responsible': 'Eva',
          'observedAt': '2026-12-10T12:00:00Z',
          'observation': '',
        },
      );
      expect(conforming.statusCode, 200);
      expect(
        (await call(
          'DELETE',
          '/api/evaluations/$evalId/answers/$itemId/attachments/$attachmentId',
        )).statusCode,
        200,
      );
      expect(
        (await call('DELETE', '$linksPath/$remainingLinkId')).statusCode,
        200,
      );
      final withoutEvidence = await object(
        await call('GET', '/api/evaluations/$evalId/score'),
      );
      expect(withoutEvidence['score']['missingEvidence'], 1);
      final replacement = await call(
        'POST',
        '/api/evaluations/$evalId/answers/$itemId/attachments',
        {
          'filename': 'respaldo.pdf',
          'description': 'Copia de respaldo',
          'contentBase64': base64Encode(utf8.encode('copia')),
        },
      );
      expect(replacement.statusCode, 201);
      final replacementId = (await object(replacement))['id'];
      final closingLink = await call('POST', linksPath, {
        'url': 'https://example.org/cierre',
        'description': 'Constancia',
      });
      expect(closingLink.statusCode, 201);
      final closingLinkId = (await object(closingLink))['id'];
      final score = await object(
        await call('GET', '/api/evaluations/$evalId/score'),
      );
      expect(score['score']['missingEvidence'], 0);
      expect(
        (await call('POST', '/api/evaluations/$evalId/finalize')).statusCode,
        200,
      );
      expect(
        (await call(
          'DELETE',
          '/api/evaluations/$evalId/answers/$itemId/attachments/$replacementId',
        )).statusCode,
        409,
      );
      expect(
        (await call('POST', linksPath, {
          'url': 'https://example.org/cierre',
          'description': 'Cerrado',
        })).statusCode,
        409,
      );
      expect(
        (await call('DELETE', '$linksPath/$closingLinkId')).statusCode,
        409,
      );
      expect(
        (await call(
          'POST',
          '/api/evaluations/$evalId/answers/$itemId/attachments',
          {
            'filename': 'otro.pdf',
            'description': 'Evidencia posterior',
            'contentBase64': base64Encode(utf8.encode('x')),
          },
        )).statusCode,
        409,
      );
      final afterClose = await call(
        'PUT',
        '/api/evaluations/$evalId/answers/$itemId',
        {
          'value': 'C',
          'responsible': 'Eva',
          'observedAt': '2026-12-10T12:00:00Z',
          'observation': '',
        },
      );
      expect(afterClose.statusCode, 409);
      expect(
        (await object(
          await call('GET', '/api/evaluations/$evalId/answers'),
        ))['answers'].single['value'],
        'C',
      );
    } finally {
      store.close();
    }
  });
}

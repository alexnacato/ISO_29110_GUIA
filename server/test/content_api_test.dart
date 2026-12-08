import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('familia nueva se publica, evalúa y protege su historial', () async {
    final directory = Directory.systemTemp.createTempSync('iso29110-content-');
    final path = '${directory.path}${Platform.pathSeparator}data.sqlite';
    try {
      var store = EvaluationStore.open(path);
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
        username: 'evaluador',
        displayName: 'Evaluador',
        password: 'otra-clave-de-prueba',
        role: UserRole.evaluator,
      );
      final evaluator = (await store.auth.login(
        'evaluador',
        'otra-clave-de-prueba',
      ))!;
      final app = createServerApp(store);

      expect(
        (await app(_request('GET', '/api/content/families'))).statusCode,
        401,
      );
      expect(
        (await app(
          _request(
            'POST',
            '/api/content/families',
            login: evaluator,
            csrf: true,
            body: {'name': 'ISO 9001', 'description': 'Calidad'},
          ),
        )).statusCode,
        403,
      );
      expect(
        (await app(
          _request(
            'POST',
            '/api/content/families',
            login: admin,
            body: {'name': 'ISO 9001', 'description': 'Calidad'},
          ),
        )).statusCode,
        403,
      );

      final family = await _created(
        app,
        _request(
          'POST',
          '/api/content/families',
          login: admin,
          csrf: true,
          body: {'name': 'ISO 9001', 'description': 'Calidad'},
        ),
      );
      final familyId = family['id'] as int;
      final partBody = {
        'familyId': familyId,
        'code': '9001:2015',
        'title': 'Sistemas de gestión de calidad',
        'group': 'Sistemas de gestión',
        'edition': '2015',
        'introduction': 'Contexto de la norma',
        'purpose': 'Mejorar la gestión',
        'audience': 'Organizaciones',
        'profiles': 'General',
        'content': 'Requisitos de gestión',
        'relationships': 'Familia ISO 9000',
        'citation': 'ISO 9001:2015',
        'sourceUrl': 'https://www.iso.org/standard/62085.html',
        'consultedOn': '2026-12-07',
        'access': 'paid',
        'active': true,
      };
      final part = await _created(
        app,
        _request(
          'POST',
          '/api/content/parts',
          login: admin,
          csrf: true,
          body: partBody,
        ),
      );
      final partId = part['id'] as int;
      expect(
        (await app(
          _request(
            'POST',
            '/api/content/parts',
            login: admin,
            csrf: true,
            body: partBody,
          ),
        )).statusCode,
        409,
      );
      expect(
        (await app(
          _request(
            'POST',
            '/api/content/parts',
            login: admin,
            csrf: true,
            body: {...partBody, 'sourceUrl': 'http://example.org'},
          ),
        )).statusCode,
        400,
      );

      final section = await _created(
        app,
        _request(
          'POST',
          '/api/content/parts/$partId/sections',
          login: admin,
          csrf: true,
          body: {
            'code': '4',
            'name': 'Contexto',
            'process': 'SGC',
            'sortOrder': 1,
            'active': true,
          },
        ),
      );
      final sectionId = section['id'] as int;
      final itemBody = {
        'code': '4.1',
        'question': '¿Se conoce el contexto?',
        'expectedEvidence': 'Análisis del contexto',
        'responsibleRole': 'Dirección',
        'source': 'ISO 9001:2015, 4.1',
        'active': true,
      };
      final item = await _created(
        app,
        _request(
          'POST',
          '/api/content/sections/$sectionId/items',
          login: admin,
          csrf: true,
          body: itemBody,
        ),
      );
      expect(
        (await app(
          _request(
            'POST',
            '/api/content/sections/$sectionId/items',
            login: admin,
            csrf: true,
            body: itemBody,
          ),
        )).statusCode,
        409,
      );

      final published = await _created(
        app,
        _request(
          'POST',
          '/api/content/parts/$partId/publish',
          login: admin,
          csrf: true,
        ),
      );
      final version = published['checklistVersionId'] as int;
      expect(store.reviewedChecklists().single.partCode, '9001:2015');
      final org = store.createOrganization(
        name: 'Equipo',
        peopleCount: 4,
        targetProfile: 'General',
      );
      final evaluation = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: version,
        evaluator: 'Alexander',
      );
      final checklistItem = store.answers.itemsForVersion(version).single;
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: checklistItem.id,
        value: AnswerValue.c,
        responsible: 'Dirección',
        observedAt: DateTime.utc(2026, 12, 7),
        observation: '',
        changedBy: 'Alexander',
      );
      expect(
        (await app(
          _request(
            'DELETE',
            '/api/content/items/${item['id']}',
            login: admin,
            csrf: true,
          ),
        )).statusCode,
        409,
      );
      expect(
        (await app(
          _request(
            'DELETE',
            '/api/content/parts/$partId',
            login: admin,
            csrf: true,
          ),
        )).statusCode,
        409,
      );
      final archived = await app(
        _request(
          'PUT',
          '/api/content/parts/$partId',
          login: admin,
          csrf: true,
          body: {...partBody, 'active': false},
        ),
      );
      expect(archived.statusCode, 200);
      expect(store.getEvaluation(evaluation.id)?.partCode, '9001:2015');
      store.close();

      store = EvaluationStore.open(path);
      expect(store.content.parts().single['active'], isFalse);
      expect(
        store.content.families().any((row) => row['name'] == 'ISO 9001'),
        isTrue,
      );
      expect(store.answers.itemsForVersion(version).single.code, '4.1');
      store.close();
    } finally {
      File(path).deleteSync();
      directory.deleteSync();
    }
  });
}

Future<Map<String, dynamic>> _created(Handler app, Request request) async {
  final response = await app(request);
  expect(response.statusCode, 201);
  return jsonDecode(await response.readAsString()) as Map<String, dynamic>;
}

Request _request(
  String method,
  String path, {
  LoginResult? login,
  bool csrf = false,
  Map<String, Object?>? body,
}) => Request(
  method,
  Uri.parse('http://localhost$path'),
  headers: {
    if (login != null) 'cookie': 'iso29110_session=${login.token}',
    if (login != null && csrf) 'x-csrf-token': login.csrfToken,
  },
  body: body == null ? null : jsonEncode(body),
);

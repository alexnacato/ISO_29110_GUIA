import 'dart:convert';

import 'package:iso_29110_server/answer_api.dart';
import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('guarda respuesta, conserva historial y aplica permisos', () async {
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
      final org = store.createOrganization(
        name: 'Equipo de prueba',
        peopleCount: 4,
        targetProfile: 'Básico',
      );
      final version = store.registerReviewedChecklist(
        partCode: '29110-5-1-2',
        version: 'solo-prueba',
        reviewedAt: DateTime.utc(2026, 12, 6),
        items: const [
          ChecklistItemDraft(
            code: 'prueba-01',
            process: 'GP',
            question: 'Pregunta de prueba',
            expectedEvidence: 'Documento',
            responsibleRole: 'GP',
            source: 'Dato de prueba, no contenido aprobado',
          ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: version,
        evaluator: 'Alexander',
      );
      final item = store.answers.itemsForVersion(version).single;
      final handler = AnswerApi(store).handler;
      final path = '/api/evaluations/${evaluation.id}/answers/${item.id}';

      expect((await handler(_request('GET', path))).statusCode, 401);
      expect(
        (await handler(
          _request(
            'PUT',
            path,
            login: consultant,
            csrf: true,
            body: _body('C'),
          ),
        )).statusCode,
        403,
      );
      expect(
        (await handler(_request('PUT', path, login: admin, body: _body('C'))))
            .statusCode,
        403,
      );

      final first = await handler(
        _request(
          'PUT',
          path,
          login: admin,
          csrf: true,
          body: {..._body('P'), 'improvementAction': 'Actualizar el plan'},
        ),
      );
      expect(first.statusCode, 200);
      expect(
        (jsonDecode(await first.readAsString()) as Map)['improvementAction'],
        'Actualizar el plan',
      );
      final second = await handler(
        _request(
          'PUT',
          path,
          login: admin,
          csrf: true,
          body: {..._body('NA'), 'naReason': 'No aplica al caso'},
        ),
      );
      expect(second.statusCode, 200);

      final read = await handler(_request('GET', path, login: consultant));
      final data =
          jsonDecode(await read.readAsString()) as Map<String, dynamic>;
      expect(data['value'], 'NA');
      expect(data['naReason'], 'No aplica al caso');

      final allAnswers = await handler(
        _request(
          'GET',
          '/api/evaluations/${evaluation.id}/answers',
          login: consultant,
        ),
      );
      expect(allAnswers.statusCode, 200);
      final answerRows =
          (jsonDecode(await allAnswers.readAsString())
                  as Map<String, dynamic>)['answers']
              as List<dynamic>;
      expect(answerRows.single['value'], 'NA');

      final history = await handler(
        _request('GET', '$path/history', login: consultant),
      );
      final events =
          (jsonDecode(await history.readAsString())
                  as Map<String, dynamic>)['history']
              as List<dynamic>;
      expect(events.map((event) => event['value']), ['P', 'NA']);
      expect(events.first['improvementAction'], 'Actualizar el plan');
      expect(events.last['changedBy'], 'Alexander');

      final items = await handler(
        _request(
          'GET',
          '/api/evaluations/${evaluation.id}/items',
          login: consultant,
        ),
      );
      final itemList =
          (jsonDecode(await items.readAsString())
                  as Map<String, dynamic>)['items']
              as List<dynamic>;
      expect(itemList.single['process'], 'GP');
      expect(
        itemList.single['source'],
        'Dato de prueba, no contenido aprobado',
      );
      expect(
        itemList.single['sourceUrl'],
        'https://www.iso.org/standard/82669.html',
      );
    } finally {
      store.close();
    }
  });
}

Map<String, Object> _body(String value) => {
  'value': value,
  'contributorRole': 'GP',
  'responsible': 'Alexander',
  'observedAt': '2026-12-06T12:00:00Z',
  'observation': 'Prueba de API',
};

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

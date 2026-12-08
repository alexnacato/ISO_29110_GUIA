import 'dart:convert';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('lista solo P/NC y conserva su acción aun tras finalizar', () async {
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
      final organization = store.createOrganization(
        name: 'Equipo',
        peopleCount: 4,
        targetProfile: 'Básico',
      );
      final version = store.registerReviewedChecklist(
        partCode: '29110-5-1-2',
        version: 'solo-prueba',
        reviewedAt: DateTime.utc(2026, 12, 6),
        items: const [
          ChecklistItemDraft(
            code: 'GP-01',
            process: 'GP',
            question: '¿Existe plan?',
            expectedEvidence: 'Plan',
            responsibleRole: 'GP',
            source: 'Dato de prueba',
          ),
          ChecklistItemDraft(
            code: 'IS-01',
            process: 'IS',
            question: '¿Existe prueba?',
            expectedEvidence: 'Resultado',
            responsibleRole: 'IS',
            source: 'Dato de prueba',
          ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: organization.id,
        checklistVersionId: version,
        evaluator: 'Alexander',
      );
      final items = store.answers.itemsForVersion(version);
      final gapItem = items.first;
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: gapItem.id,
        value: AnswerValue.p,
        responsible: 'Alexander',
        observedAt: DateTime.utc(2026, 12, 6),
        observation: 'Plan incompleto',
        changedBy: 'Alexander',
      );
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: items.last.id,
        value: AnswerValue.c,
        responsible: 'Alexander',
        observedAt: DateTime.utc(2026, 12, 6),
        observation: 'Prueba disponible',
        changedBy: 'Alexander',
      );
      store.finalizeEvaluation(evaluation.id);
      final handler = createServerApp(store);
      final path = '/api/evaluations/${evaluation.id}/improvements';

      expect((await handler(_request('GET', path))).statusCode, 401);
      final firstRead = await handler(_request('GET', path, login: consultant));
      final gaps =
          (jsonDecode(await firstRead.readAsString())
                  as Map<String, dynamic>)['gaps']
              as List<dynamic>;
      expect(gaps, hasLength(1));
      expect(gaps.single['code'], 'GP-01');
      expect(gaps.single['value'], 'P');
      expect(gaps.single['action'], isNull);

      final actionPath = '$path/${gapItem.id}';
      final body = {
        'description': 'Completar el plan y solicitar revisión.',
        'owner': 'Leidy',
        'dueAt': '2026-12-15',
      };
      expect(
        (await handler(_request('PUT', actionPath, login: admin, body: body)))
            .statusCode,
        403,
      );
      expect(
        (await handler(
          _request(
            'PUT',
            actionPath,
            login: consultant,
            csrf: true,
            body: body,
          ),
        )).statusCode,
        403,
      );
      expect(
        (await handler(
          _request(
            'PUT',
            '$path/${items.last.id}',
            login: admin,
            csrf: true,
            body: body,
          ),
        )).statusCode,
        409,
      );
      expect(
        (await handler(
          _request(
            'PUT',
            actionPath,
            login: admin,
            csrf: true,
            body: {...body, 'dueAt': '2026-02-30'},
          ),
        )).statusCode,
        400,
      );
      final saved = await handler(
        _request('PUT', actionPath, login: admin, csrf: true, body: body),
      );
      expect(saved.statusCode, 200);
      final secondRead = await handler(
        _request('GET', path, login: consultant),
      );
      final savedGaps =
          (jsonDecode(await secondRead.readAsString())
                  as Map<String, dynamic>)['gaps']
              as List<dynamic>;
      expect(savedGaps.single['action']['owner'], 'Leidy');
      expect(savedGaps.single['action']['dueAt'], '2026-12-15');
    } finally {
      store.close();
    }
  });
}

Request _request(
  String method,
  String path, {
  LoginResult? login,
  bool csrf = false,
  Map<String, String>? body,
}) => Request(
  method,
  Uri.parse('http://localhost$path'),
  headers: {
    if (login != null) 'cookie': 'iso29110_session=${login.token}',
    if (login != null && csrf) 'x-csrf-token': login.csrfToken,
  },
  body: body == null ? null : jsonEncode(body),
);

import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/evidence_api.dart';
import 'package:iso_29110_server/score_service.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('varios enlaces cambian el estado y respetan roles y cierre', () async {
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
      final (evaluationId, itemId) = _createAnswer(store);
      expect(
        store.getEvaluation(evaluationId)?.applicationState,
        'nearlyCompliant',
      );
      final handler = EvidenceApi(store).handler;
      final path = '/api/evaluations/$evaluationId/answers/$itemId/evidences';

      expect((await handler(_request('GET', path))).statusCode, 401);
      expect(
        (await handler(
          _request(
            'POST',
            path,
            login: consultant,
            csrf: true,
            body: {'url': 'https://example.org/plan', 'description': 'Plan'},
          ),
        )).statusCode,
        403,
      );
      expect(
        (await handler(
          _request(
            'POST',
            path,
            login: admin,
            body: {'url': 'https://example.org/plan', 'description': 'Plan'},
          ),
        )).statusCode,
        403,
      );
      expect(
        (await handler(
          _request(
            'POST',
            path,
            login: admin,
            csrf: true,
            body: {'url': 'ftp://example.org/plan', 'description': 'Plan'},
          ),
        )).statusCode,
        400,
      );
      expect(
        (await handler(
          _request(
            'POST',
            path,
            login: admin,
            csrf: true,
            body: {'url': 'https://example.org/plan', 'description': '  '},
          ),
        )).statusCode,
        400,
      );

      final first = await handler(
        _request(
          'POST',
          path,
          login: admin,
          csrf: true,
          body: {
            'url': 'http://example.org/plan',
            'description': 'Plan inicial',
          },
        ),
      );
      final firstId =
          (jsonDecode(await first.readAsString()) as Map<String, dynamic>)['id']
              as int;
      expect(first.statusCode, 201);
      expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
      expect(
        ScoreService(store).forEvaluation(evaluationId)?.summary.state.name,
        'compliant',
      );
      final second = await handler(
        _request(
          'POST',
          path,
          login: admin,
          csrf: true,
          body: {
            'url': 'https://example.org/acta',
            'description': 'Acta firmada',
          },
        ),
      );
      final secondId =
          (jsonDecode(await second.readAsString())
                  as Map<String, dynamic>)['id']
              as int;
      expect(second.statusCode, 201);

      final read = await handler(_request('GET', path, login: consultant));
      final rows =
          (jsonDecode(await read.readAsString())
                  as Map<String, dynamic>)['evidences']
              as List<dynamic>;
      expect(rows, hasLength(2));
      expect(rows.map((row) => row['description']), [
        'Plan inicial',
        'Acta firmada',
      ]);
      expect(rows.first['type'], 'link');

      expect(
        (await handler(
          _request('DELETE', '$path/$firstId', login: consultant, csrf: true),
        )).statusCode,
        403,
      );
      expect(
        (await handler(
          _request('DELETE', '$path/$firstId', login: admin, csrf: true),
        )).statusCode,
        204,
      );
      expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
      expect(
        (await handler(
          _request('DELETE', '$path/$secondId', login: admin, csrf: true),
        )).statusCode,
        204,
      );
      expect(
        store.getEvaluation(evaluationId)?.applicationState,
        'nearlyCompliant',
      );
      expect(
        ScoreService(store).forEvaluation(evaluationId)?.summary.state.name,
        'nearlyCompliant',
      );

      store.finalizeEvaluation(evaluationId);
      expect(
        (await handler(
          _request(
            'POST',
            path,
            login: admin,
            csrf: true,
            body: {'url': 'https://example.org/nueva', 'description': 'Nueva'},
          ),
        )).statusCode,
        409,
      );
      expect(
        (await handler(_request('GET', path, login: consultant))).statusCode,
        200,
      );
    } finally {
      store.close();
    }
  });

  test('los enlaces persisten al reabrir SQLite', () {
    final directory = Directory.systemTemp.createTempSync('iso29110-evidence-');
    final path = '${directory.path}${Platform.pathSeparator}data.sqlite';
    try {
      var store = EvaluationStore.open(path);
      final (evaluationId, itemId) = _createAnswer(store);
      store.evidences.addLink(
        evaluationId: evaluationId,
        itemId: itemId,
        url: 'https://example.org/plan',
        description: 'Plan de proyecto',
        createdBy: 'Alexander',
      );
      store.close();

      store = EvaluationStore.open(path);
      final answer = store.answers.getAnswer(
        evaluationId: evaluationId,
        itemId: itemId,
      )!;
      expect(
        store.evidences.linksForAnswer(answer.id).single.description,
        'Plan de proyecto',
      );
      expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
      store.close();
    } finally {
      File(path).deleteSync();
      directory.deleteSync();
    }
  });
}

(int, int) _createAnswer(EvaluationStore store) {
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
        code: 'GP.1',
        process: 'GP',
        question: '¿Existe un plan?',
        expectedEvidence: 'Plan',
        responsibleRole: 'Gestor',
        source: 'Dato de prueba',
      ),
    ],
  );
  final evaluation = store.createEvaluation(
    organizationId: org.id,
    checklistVersionId: version,
    evaluator: 'Alexander',
  );
  final item = store.answers.itemsForVersion(version).single;
  store.answers.saveAnswer(
    evaluationId: evaluation.id,
    itemId: item.id,
    value: AnswerValue.c,
    responsible: 'Responsable',
    observedAt: DateTime.utc(2026, 12, 6),
    observation: '',
    changedBy: 'Alexander',
  );
  return (evaluation.id, item.id);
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

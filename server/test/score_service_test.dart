import 'dart:convert';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/score.dart';
import 'package:iso_29110_server/score_service.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('promedia solo la evaluación más reciente de cada parte aplicable', () {
    final store = EvaluationStore.inMemory();
    try {
      final org = store.createOrganization(
        name: 'Equipo',
        peopleCount: 4,
        targetProfile: 'Básico',
      );
      final firstVersion = _version(store, '29110-3-1');
      final secondVersion = _version(store, '29110-5-3');
      final naVersion = _version(store, '29110-1-2');
      final old = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: firstVersion,
        evaluator: 'Alexander',
      );
      _answer(store, old, AnswerValue.c, evidence: true);
      final recent = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: firstVersion,
        evaluator: 'Alexander',
      );
      _answer(store, recent, AnswerValue.nc);
      final other = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: secondVersion,
        evaluator: 'Alexander',
      );
      _answer(store, other, AnswerValue.c, evidence: true);
      final allNa = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: naVersion,
        evaluator: 'Alexander',
      );
      _answer(store, allNa, AnswerValue.na);

      final result = ScoreService(store).forOrganization(org.id)!;
      expect(result.latest, hasLength(3));
      expect(
        result.latest.map((entry) => entry.evaluation.id),
        isNot(contains(old.id)),
      );
      expect(result.includedNorms, 2);
      expect(result.averagePercent, 50);
      expect(result.gaps, 1);
      expect(result.states[ApplicationState.starting], 1);
      expect(result.states[ApplicationState.compliant], 1);
      expect(result.states[ApplicationState.notApplicable], 1);
    } finally {
      store.close();
    }
  });

  test('la API protegida calcula desde la respuesta persistida', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final login = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      final org = store.createOrganization(
        name: 'Equipo',
        peopleCount: 4,
        targetProfile: 'Básico',
      );
      final version = _version(store, '29110-3-1');
      final evaluation = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: version,
        evaluator: 'Alexander',
      );
      _answer(store, evaluation, AnswerValue.c);
      final app = createServerApp(store);
      final path = '/api/evaluations/${evaluation.id}/score';
      expect(
        (await app(Request('GET', Uri.parse('http://localhost$path'))))
            .statusCode,
        401,
      );
      final response = await app(
        Request(
          'GET',
          Uri.parse('http://localhost$path'),
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      expect(response.statusCode, 200);
      final data =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      expect(data['score']['percent'], 100);
      expect(data['score']['state'], 'nearlyCompliant');
      expect(data['notice'], contains('convención académica'));
      final item = store.answers.itemsForVersion(version).single;
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: item.id,
        value: AnswerValue.nc,
        responsible: 'Alexander',
        observedAt: DateTime.utc(2026),
        observation: 'El equipo aún no tiene el plan del proyecto.',
        changedBy: 'Alexander',
        improvementAction: 'Preparar plan',
      );
      final dashboard = await app(
        Request(
          'GET',
          Uri.parse('http://localhost/api/organizations/${org.id}/score'),
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      final body =
          jsonDecode(await dashboard.readAsString()) as Map<String, dynamic>;
      expect(body['gapDetails'].single['question'], 'Pregunta de prueba');
      expect(body['gapDetails'].single['improvementAction'], 'Preparar plan');
    } finally {
      store.close();
    }
  });
}

int _version(EvaluationStore store, String code) =>
    store.registerReviewedChecklist(
      partCode: code,
      version: 'solo-prueba',
      reviewedAt: DateTime.utc(2026, 12, 6),
      items: const [
        ChecklistItemDraft(
          code: 'item-01',
          process: 'GP',
          question: 'Pregunta de prueba',
          expectedEvidence: 'Documento',
          responsibleRole: 'GP',
          source: 'Dato de prueba, no contenido aprobado',
        ),
      ],
    );

void _answer(
  EvaluationStore store,
  Evaluation evaluation,
  AnswerValue value, {
  bool evidence = false,
}) {
  final item = store.answers
      .itemsForVersion(evaluation.checklistVersionId)
      .single;
  store.answers.saveAnswer(
    evaluationId: evaluation.id,
    itemId: item.id,
    value: value,
    responsible: 'Alexander',
    observedAt: DateTime.utc(2026, 12, 6),
    observation: 'Prueba',
    changedBy: 'Alexander',
    evidenceUrl: evidence ? 'https://example.org/evidencia' : null,
    naReason: value == AnswerValue.na ? 'No aplica al caso' : null,
  );
}

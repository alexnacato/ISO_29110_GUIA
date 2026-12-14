import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:test/test.dart';

const _item = ChecklistItemDraft(
  code: '29110-3-1-01',
  process: 'Evaluación',
  question: 'Pregunta ficticia para probar el sistema',
  expectedEvidence: 'Enlace o archivo de prueba',
  responsibleRole: 'Evaluador',
  source: 'Caso de prueba; no contenido de la norma',
);

void main() {
  late EvaluationStore store;
  late int evaluationId;
  late int itemId;

  setUp(() {
    store = EvaluationStore.inMemory();
    final organization = store.createOrganization(
      name: 'VSE de prueba',
      peopleCount: 4,
      targetProfile: 'Básico',
    );
    final versionId = store.registerReviewedChecklist(
      partCode: '29110-3-1',
      version: 'prueba-1',
      reviewedAt: DateTime.utc(2026, 12, 6),
      items: const [_item],
    );
    itemId = store.answers.itemsForVersion(versionId).single.id;
    evaluationId = store
        .createEvaluation(
          organizationId: organization.id,
          checklistVersionId: versionId,
          evaluator: 'Alexander',
        )
        .id;
  });

  tearDown(() => store.close());

  test('guarda C, P, NC y NA con una respuesta vigente e historial', () {
    final observedAt = DateTime.utc(2026, 12, 6);
    for (final value in AnswerValue.values) {
      store.answers.saveAnswer(
        evaluationId: evaluationId,
        itemId: itemId,
        value: value,
        responsible: 'Alexander',
        observedAt: observedAt,
        observation: 'Observación de prueba',
        changedBy: 'Alexander',
        evidenceUrl: value == AnswerValue.c
            ? 'https://example.org/evidencia'
            : null,
        naReason: value == AnswerValue.na ? 'No corresponde' : null,
      );
    }

    final current = store.answers.getAnswer(
      evaluationId: evaluationId,
      itemId: itemId,
    )!;
    expect(current.value, AnswerValue.na);
    expect(current.naReason, 'No corresponde');
    final history = store.answers.historyFor(current.id);
    expect(history.map((event) => event.value), AnswerValue.values);
    expect(history.first.evidenceUrl, 'https://example.org/evidencia');
    expect(history.last.naReason, 'No corresponde');
  });

  test('exige justificar NA y las brechas, y valida enlaces HTTP(S)', () {
    final observedAt = DateTime.utc(2026, 12, 6);
    for (final outcome in [AnswerValue.na, AnswerValue.p, AnswerValue.nc]) {
      expect(
        () => store.answers.saveAnswer(
          evaluationId: evaluationId,
          itemId: itemId,
          value: outcome,
          responsible: 'Alexander',
          observedAt: observedAt,
          observation: '',
          changedBy: 'Alexander',
        ),
        throwsArgumentError,
      );
    }
    final withHttp = store.answers.saveAnswer(
      evaluationId: evaluationId,
      itemId: itemId,
      value: AnswerValue.c,
      responsible: 'Alexander',
      observedAt: observedAt,
      observation: '',
      changedBy: 'Alexander',
      evidenceUrl: 'http://example.org/evidencia',
    );
    expect(withHttp.evidenceUrl, 'http://example.org/evidencia');
    expect(
      () => store.answers.saveAnswer(
        evaluationId: evaluationId,
        itemId: itemId,
        value: AnswerValue.c,
        responsible: 'Alexander',
        observedAt: observedAt,
        observation: '',
        changedBy: 'Alexander',
        evidenceUrl: 'ftp://example.org/evidencia',
      ),
      throwsArgumentError,
    );
    expect(
      store.answers
          .getAnswer(evaluationId: evaluationId, itemId: itemId)
          ?.evidenceUrl,
      'http://example.org/evidencia',
    );
  });

  test('revierte toda la versión si un ID de ítem se repite', () {
    expect(
      () => store.registerReviewedChecklist(
        partCode: '29110-5-3',
        version: 'prueba-duplicada',
        reviewedAt: DateTime.utc(2026, 12, 6),
        items: const [_item, _item],
      ),
      throwsA(isA<Exception>()),
    );
    final validId = store.registerReviewedChecklist(
      partCode: '29110-5-3',
      version: 'prueba-duplicada',
      reviewedAt: DateTime.utc(2026, 12, 6),
      items: const [_item],
    );
    expect(store.answers.itemsForVersion(validId), hasLength(1));
  });

  test('guarda resultado exacto y bloquea respuestas al finalizar', () {
    expect(store.getEvaluation(evaluationId)?.scorePercent, 0);
    expect(store.getEvaluation(evaluationId)?.applicationState, 'notStarted');
    store.answers.saveAnswer(
      evaluationId: evaluationId,
      itemId: itemId,
      value: AnswerValue.c,
      responsible: 'Alexander',
      observedAt: DateTime.utc(2026, 12, 6),
      observation: 'Prueba',
      changedBy: 'Alexander',
    );
    expect(store.getEvaluation(evaluationId)?.scorePercent, 100);
    expect(
      store.getEvaluation(evaluationId)?.applicationState,
      'nearlyCompliant',
    );
    store.answers.saveAnswer(
      evaluationId: evaluationId,
      itemId: itemId,
      value: AnswerValue.c,
      responsible: 'Alexander',
      observedAt: DateTime.utc(2026, 12, 6),
      observation: 'Prueba',
      changedBy: 'Alexander',
      evidenceUrl: 'https://example.org/prueba',
    );
    expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
    final finalEvaluation = store.finalizeEvaluation(evaluationId);
    expect(finalEvaluation.status, 'finalized');
    expect(finalEvaluation.finalizedAt, isNotNull);
    expect(finalEvaluation.scorePercent, 100);
    expect(
      () => store.answers.saveAnswer(
        evaluationId: evaluationId,
        itemId: itemId,
        value: AnswerValue.nc,
        responsible: 'Alexander',
        observedAt: DateTime.utc(2026, 12, 6),
        observation: 'Intento posterior',
        changedBy: 'Alexander',
      ),
      throwsStateError,
    );
    expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
  });
}

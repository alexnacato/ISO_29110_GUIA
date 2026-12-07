import 'dart:io';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:test/test.dart';

void main() {
  test('guarda y reabre una organización y evaluación en otra conexión', () {
    final directory = Directory.systemTemp.createTempSync('iso29110-test-');
    final databasePath =
        '${directory.path}${Platform.pathSeparator}data.sqlite';
    try {
      var store = EvaluationStore.open(databasePath);
      final organization = store.createOrganization(
        name: 'Equipo de prueba',
        peopleCount: 4,
        targetProfile: 'Básico',
      );
      final checklistId = store.registerReviewedChecklist(
        partCode: '29110-5-1-2',
        version: 'prueba-1',
        reviewedAt: DateTime.utc(2026, 12, 6),
        items: const [
          ChecklistItemDraft(
            code: '29110-5-1-2-01',
            process: 'GP',
            question: 'Pregunta de prueba',
            expectedEvidence: 'Documento de prueba',
            responsibleRole: 'GP',
            source: 'Dato de prueba, no norma revisada',
          ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: organization.id,
        checklistVersionId: checklistId,
        evaluator: 'Alexander',
      );
      store.close();

      store = EvaluationStore.open(databasePath);
      expect(store.getOrganization(organization.id)?.name, 'Equipo de prueba');
      expect(store.getOrganization(organization.id)?.peopleCount, 4);
      expect(store.getEvaluation(evaluation.id)?.partCode, '29110-5-1-2');
      expect(store.getEvaluation(evaluation.id)?.status, 'in_progress');
      expect(store.evaluationsForOrganization(organization.id), hasLength(1));
      store.close();
    } finally {
      directory.deleteSync(recursive: true);
    }
  });

  test('acepta más de 25 personas con advertencia y exige lista revisada', () {
    final store = EvaluationStore.inMemory();
    try {
      final large = store.createOrganization(
        name: 'Grande',
        peopleCount: 26,
        targetProfile: 'Básico',
      );
      expect(store.getOrganization(large.id)?.peopleCount, 26);
      expect(store.getOrganization(large.id)?.exceedsVseSize, isTrue);
      expect(
        () => store.createOrganization(
          name: 'Inválida',
          peopleCount: 0,
          targetProfile: 'Básico',
        ),
        throwsRangeError,
      );
      final organization = store.createOrganization(
        name: 'Pequeña',
        peopleCount: 5,
        targetProfile: 'Básico',
      );
      expect(organization.exceedsVseSize, isFalse);
      expect(
        () => store.createEvaluation(
          organizationId: organization.id,
          checklistVersionId: 999,
          evaluator: 'Alexander',
        ),
        throwsStateError,
      );
    } finally {
      store.close();
    }
  });
}

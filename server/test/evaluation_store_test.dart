import 'dart:io';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:sqlite3/sqlite3.dart';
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

  test('migra una base anterior y calcula el estado de sus evaluaciones', () {
    final directory = Directory.systemTemp.createTempSync('iso29110-old-');
    final path = '${directory.path}${Platform.pathSeparator}data.sqlite';
    try {
      final db = sqlite3.open(path);
      db.execute('''CREATE TABLE organizations (
        id INTEGER PRIMARY KEY, name TEXT NOT NULL, people_count INTEGER NOT NULL,
        target_profile TEXT NOT NULL, created_at TEXT NOT NULL)''');
      db.execute('''CREATE TABLE checklist_versions (
        id INTEGER PRIMARY KEY, part_code TEXT NOT NULL,
        version TEXT NOT NULL, reviewed_at TEXT)''');
      db.execute(
        '''CREATE TABLE evaluations (
        id INTEGER PRIMARY KEY, organization_id INTEGER NOT NULL,
        checklist_version_id INTEGER NOT NULL, evaluator TEXT NOT NULL,
        status TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
      );
      db.execute('''CREATE TABLE checklist_items (
        id INTEGER PRIMARY KEY, checklist_version_id INTEGER NOT NULL,
        code TEXT NOT NULL, process TEXT NOT NULL, question TEXT NOT NULL,
        expected_evidence TEXT NOT NULL, responsible_role TEXT NOT NULL,
        source TEXT NOT NULL)''');
      db.execute(
        "INSERT INTO organizations VALUES "
        "(1, 'Equipo', 4, 'Básico', '2026-12-06T00:00:00Z')",
      );
      db.execute(
        "INSERT INTO checklist_versions VALUES "
        "(1, '29110-3-1', 'prueba', '2026-12-06T00:00:00Z')",
      );
      db.execute(
        "INSERT INTO checklist_items VALUES "
        "(1, 1, 'item-01', 'GP', 'Pregunta', 'Documento', 'GP', 'Prueba')",
      );
      db.execute(
        "INSERT INTO evaluations VALUES "
        "(1, 1, 1, 'Alexander', 'in_progress', "
        "'2026-12-06T00:00:00Z', '2026-12-06T00:00:00Z')",
      );
      db.close();

      final store = EvaluationStore.open(path);
      expect(store.getEvaluation(1)?.scorePercent, 0);
      expect(store.getEvaluation(1)?.applicationState, 'notStarted');
      store.close();
    } finally {
      directory.deleteSync(recursive: true);
    }
  });
}

import 'dart:io';
import 'dart:typed_data';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  test('conserva un adjunto anterior al añadir descripción y enlaces', () {
    final directory = Directory.systemTemp.createTempSync('iso-evidencia-');
    final path = '${directory.path}${Platform.pathSeparator}datos.sqlite';
    try {
      final store = EvaluationStore.open(path);
      final organization = store.createOrganization(
        name: 'Equipo',
        peopleCount: 3,
        targetProfile: 'Básico',
      );
      final version = store.registerReviewedChecklist(
        partCode: '29110-3-1',
        version: 'prueba',
        reviewedAt: DateTime.utc(2026),
        items: const [
          ChecklistItemDraft(
            code: 'P-1',
            process: 'GP',
            question: '¿Existe?',
            expectedEvidence: 'Acta',
            responsibleRole: 'GP',
            source: 'Prueba',
          ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: organization.id,
        checklistVersionId: version,
        evaluator: 'Eva',
      );
      final item = store.answers.itemsForVersion(version).single;
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: item.id,
        value: AnswerValue.c,
        responsible: 'Eva',
        observedAt: DateTime.utc(2026),
        observation: '',
        changedBy: 'Eva',
      );
      final attachmentId = store.answers.addAttachment(
        evaluationId: evaluation.id,
        itemId: item.id,
        filename: 'anterior.txt',
        content: Uint8List.fromList([1, 2, 3]),
        createdBy: 'Eva',
      );
      store.close();

      final oldDb = sqlite3.open(path);
      oldDb.execute('ALTER TABLE answer_attachments DROP COLUMN description');
      oldDb.execute('DROP TABLE answer_evidence_links');
      oldDb.close();

      final reopened = EvaluationStore.open(path);
      expect(
        reopened.answers
            .attachmentsFor(evaluation.id, item.id)
            .single['description'],
        '',
      );
      expect(
        reopened.answers.attachmentContent(
          evaluation.id,
          item.id,
          attachmentId,
        ),
        [1, 2, 3],
      );
      expect(
        reopened.answers.evidenceLinksFor(evaluation.id, item.id),
        isEmpty,
      );
      reopened.close();
    } finally {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
      directory.deleteSync();
    }
  });
}

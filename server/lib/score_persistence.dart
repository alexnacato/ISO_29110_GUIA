import 'package:sqlite3/sqlite3.dart';

import 'answer_value.dart';
import 'score.dart';

/// Carga los ítems de la versión de una evaluación y su respuesta vigente.
ScoreSummary calculateStoredScore(Database db, int evaluationId) {
  final rows = db.select(
    '''
    SELECT i.process, a.value, a.evidence_url,
           EXISTS(SELECT 1 FROM evidences x WHERE x.answer_id = a.id)
             AS has_extra_evidence,
           EXISTS(SELECT 1 FROM evidence_files f WHERE f.answer_id = a.id)
             AS has_file_evidence
    FROM evaluations e
    JOIN checklist_items i ON i.checklist_version_id = e.checklist_version_id
    LEFT JOIN answers a ON a.evaluation_id = e.id AND a.item_id = i.id
    WHERE e.id = ?
  ''',
    [evaluationId],
  );
  return const ScoreCalculator().calculate([
    for (final row in rows)
      ScoreItem(
        process: row['process'] as String,
        value: row['value'] == null
            ? null
            : AnswerValue.values.byName((row['value'] as String).toLowerCase()),
        hasEvidence:
            ((row['evidence_url'] as String?)?.isNotEmpty ?? false) ||
            (row['has_extra_evidence'] as int) == 1 ||
            (row['has_file_evidence'] as int) == 1,
      ),
  ]);
}

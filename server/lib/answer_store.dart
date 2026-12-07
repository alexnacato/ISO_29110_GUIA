import 'package:sqlite3/sqlite3.dart';

import 'answer_value.dart';
import 'score_persistence.dart';

export 'answer_value.dart';

class ChecklistItemDraft {
  const ChecklistItemDraft({
    required this.code,
    required this.process,
    required this.question,
    required this.expectedEvidence,
    required this.responsibleRole,
    required this.source,
  });

  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;
}

class ChecklistAnswerStore {
  ChecklistAnswerStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS checklist_items (
        id INTEGER PRIMARY KEY,
        checklist_version_id INTEGER NOT NULL REFERENCES checklist_versions(id),
        code TEXT NOT NULL,
        process TEXT NOT NULL,
        question TEXT NOT NULL,
        expected_evidence TEXT NOT NULL,
        responsible_role TEXT NOT NULL,
        source TEXT NOT NULL,
        UNIQUE (checklist_version_id, code)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS answers (
        id INTEGER PRIMARY KEY,
        evaluation_id INTEGER NOT NULL REFERENCES evaluations(id),
        item_id INTEGER NOT NULL REFERENCES checklist_items(id),
        value TEXT NOT NULL CHECK (value IN ('C', 'P', 'NC', 'NA')),
        responsible TEXT NOT NULL,
        observed_at TEXT NOT NULL,
        observation TEXT NOT NULL,
        evidence_url TEXT,
        na_reason TEXT,
        updated_at TEXT NOT NULL,
        UNIQUE (evaluation_id, item_id)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS answer_history (
        id INTEGER PRIMARY KEY,
        answer_id INTEGER NOT NULL REFERENCES answers(id),
        value TEXT NOT NULL,
        responsible TEXT NOT NULL,
        observed_at TEXT NOT NULL,
        observation TEXT NOT NULL,
        evidence_url TEXT,
        na_reason TEXT,
        changed_by TEXT NOT NULL,
        changed_at TEXT NOT NULL
      )
    ''');
  }

  final Database _db;

  List<ChecklistItem> itemsForVersion(int versionId) => _db
      .select(
        'SELECT id, checklist_version_id, code, process, question, '
        'expected_evidence, responsible_role, source '
        'FROM checklist_items WHERE checklist_version_id = ? ORDER BY id',
        [versionId],
      )
      .map(ChecklistItem.fromRow)
      .toList(growable: false);

  Answer saveAnswer({
    required int evaluationId,
    required int itemId,
    required AnswerValue value,
    required String responsible,
    required DateTime observedAt,
    required String observation,
    required String changedBy,
    String? evidenceUrl,
    String? naReason,
  }) {
    final cleanResponsible = responsible.trim();
    final cleanChangedBy = changedBy.trim();
    final cleanReason = naReason?.trim();
    final cleanEvidence = evidenceUrl?.trim();
    if (cleanResponsible.isEmpty || cleanChangedBy.isEmpty) {
      throw ArgumentError('Responsable y autor del cambio son obligatorios.');
    }
    if (value == AnswerValue.na &&
        (cleanReason == null || cleanReason.isEmpty)) {
      throw ArgumentError('NA requiere un motivo.');
    }
    if (cleanEvidence != null && cleanEvidence.isNotEmpty) {
      final url = Uri.tryParse(cleanEvidence);
      if (url == null || url.scheme != 'https' || url.host.isEmpty) {
        throw ArgumentError('La evidencia debe ser una URL HTTPS.');
      }
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final observed = observedAt.toUtc().toIso8601String();
    final encoded = value.name.toUpperCase();
    final evidence = cleanEvidence == null || cleanEvidence.isEmpty
        ? null
        : cleanEvidence;
    final reason = value == AnswerValue.na ? cleanReason : null;
    _db.execute('BEGIN IMMEDIATE');
    try {
      final membership = _db.select(
        '''
        SELECT e.status FROM evaluations e
        JOIN checklist_items i ON i.checklist_version_id = e.checklist_version_id
        WHERE e.id = ? AND i.id = ?
      ''',
        [evaluationId, itemId],
      );
      if (membership.isEmpty) {
        throw StateError('El ítem no pertenece a esta evaluación.');
      }
      if (membership.single['status'] != 'in_progress') {
        throw StateError('La evaluación no admite cambios.');
      }
      final existing = _db.select(
        'SELECT id FROM answers WHERE evaluation_id = ? AND item_id = ?',
        [evaluationId, itemId],
      );
      final int answerId;
      if (existing.isEmpty) {
        _db.execute(
          '''
          INSERT INTO answers (evaluation_id, item_id, value, responsible,
            observed_at, observation, evidence_url, na_reason, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
          [
            evaluationId,
            itemId,
            encoded,
            cleanResponsible,
            observed,
            observation.trim(),
            evidence,
            reason,
            now,
          ],
        );
        answerId =
            _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
      } else {
        answerId = existing.single['id'] as int;
        _db.execute(
          '''
          UPDATE answers SET value = ?, responsible = ?, observed_at = ?,
            observation = ?, evidence_url = ?, na_reason = ?, updated_at = ?
          WHERE id = ?
        ''',
          [
            encoded,
            cleanResponsible,
            observed,
            observation.trim(),
            evidence,
            reason,
            now,
            answerId,
          ],
        );
      }
      _db.execute(
        '''
        INSERT INTO answer_history (answer_id, value, responsible,
          observed_at, observation, evidence_url, na_reason,
          changed_by, changed_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
        [
          answerId,
          encoded,
          cleanResponsible,
          observed,
          observation.trim(),
          evidence,
          reason,
          cleanChangedBy,
          now,
        ],
      );
      final score = calculateStoredScore(_db, evaluationId);
      _db.execute(
        'UPDATE evaluations SET score_percent = ?, application_state = ?, '
        'updated_at = ? WHERE id = ?',
        [score.percent, score.state.name, now, evaluationId],
      );
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
    return getAnswer(evaluationId: evaluationId, itemId: itemId)!;
  }

  Answer? getAnswer({required int evaluationId, required int itemId}) {
    final rows = _db.select(
      '''
      SELECT id, evaluation_id, item_id, value, responsible, observed_at,
             observation, evidence_url, na_reason, updated_at
      FROM answers WHERE evaluation_id = ? AND item_id = ?
    ''',
      [evaluationId, itemId],
    );
    return rows.isEmpty ? null : Answer.fromRow(rows.single);
  }

  List<Answer> answersForEvaluation(int evaluationId) => _db
      .select(
        '''
        SELECT id, evaluation_id, item_id, value, responsible, observed_at,
               observation, evidence_url, na_reason, updated_at
        FROM answers WHERE evaluation_id = ? ORDER BY item_id
      ''',
        [evaluationId],
      )
      .map(Answer.fromRow)
      .toList(growable: false);

  List<AnswerEvent> historyFor(int answerId) => _db
      .select(
        '''
        SELECT id, answer_id, value, responsible, observed_at, observation,
               evidence_url, na_reason, changed_by, changed_at
        FROM answer_history WHERE answer_id = ? ORDER BY id
      ''',
        [answerId],
      )
      .map(AnswerEvent.fromRow)
      .toList(growable: false);
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.versionId,
    required this.code,
    required this.process,
    required this.question,
    required this.expectedEvidence,
    required this.responsibleRole,
    required this.source,
  });

  final int id;
  final int versionId;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;

  factory ChecklistItem.fromRow(Row row) => ChecklistItem(
    id: row['id'] as int,
    versionId: row['checklist_version_id'] as int,
    code: row['code'] as String,
    process: row['process'] as String,
    question: row['question'] as String,
    expectedEvidence: row['expected_evidence'] as String,
    responsibleRole: row['responsible_role'] as String,
    source: row['source'] as String,
  );
}

class Answer {
  const Answer({
    required this.id,
    required this.evaluationId,
    required this.itemId,
    required this.value,
    required this.responsible,
    required this.observedAt,
    required this.observation,
    required this.evidenceUrl,
    required this.naReason,
    required this.updatedAt,
  });

  final int id;
  final int evaluationId;
  final int itemId;
  final AnswerValue value;
  final String responsible;
  final DateTime observedAt;
  final String observation;
  final String? evidenceUrl;
  final String? naReason;
  final DateTime updatedAt;

  factory Answer.fromRow(Row row) => Answer(
    id: row['id'] as int,
    evaluationId: row['evaluation_id'] as int,
    itemId: row['item_id'] as int,
    value: AnswerValue.values.byName((row['value'] as String).toLowerCase()),
    responsible: row['responsible'] as String,
    observedAt: DateTime.parse(row['observed_at'] as String),
    observation: row['observation'] as String,
    evidenceUrl: row['evidence_url'] as String?,
    naReason: row['na_reason'] as String?,
    updatedAt: DateTime.parse(row['updated_at'] as String),
  );
}

class AnswerEvent {
  const AnswerEvent({
    required this.id,
    required this.answerId,
    required this.value,
    required this.responsible,
    required this.observedAt,
    required this.observation,
    required this.evidenceUrl,
    required this.naReason,
    required this.changedBy,
    required this.changedAt,
  });

  final int id;
  final int answerId;
  final AnswerValue value;
  final String responsible;
  final DateTime observedAt;
  final String observation;
  final String? evidenceUrl;
  final String? naReason;
  final String changedBy;
  final DateTime changedAt;

  factory AnswerEvent.fromRow(Row row) => AnswerEvent(
    id: row['id'] as int,
    answerId: row['answer_id'] as int,
    value: AnswerValue.values.byName((row['value'] as String).toLowerCase()),
    responsible: row['responsible'] as String,
    observedAt: DateTime.parse(row['observed_at'] as String),
    observation: row['observation'] as String,
    evidenceUrl: row['evidence_url'] as String?,
    naReason: row['na_reason'] as String?,
    changedBy: row['changed_by'] as String,
    changedAt: DateTime.parse(row['changed_at'] as String),
  );
}

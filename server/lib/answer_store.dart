import 'dart:convert';
import 'dart:typed_data';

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
    this.sourceUrl,
    this.criteria = const {},
  });

  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;
  final String? sourceUrl;
  final Map<AnswerValue, String> criteria;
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
        source_url TEXT,
        criteria_json TEXT NOT NULL DEFAULT '{}',
        UNIQUE (checklist_version_id, code)
      )
    ''');
    final itemColumns = _db.select('PRAGMA table_info(checklist_items)');
    if (!itemColumns.any((column) => column['name'] == 'source_url')) {
      _db.execute('ALTER TABLE checklist_items ADD COLUMN source_url TEXT');
    }
    if (!itemColumns.any((column) => column['name'] == 'criteria_json')) {
      _db.execute(
        "ALTER TABLE checklist_items ADD COLUMN criteria_json TEXT NOT NULL DEFAULT '{}'",
      );
    }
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
    for (final table in ['answers', 'answer_history']) {
      final columns = _db.select('PRAGMA table_info($table)');
      if (!columns.any((column) => column['name'] == 'improvement_action')) {
        _db.execute(
          "ALTER TABLE $table ADD COLUMN improvement_action TEXT NOT NULL DEFAULT ''",
        );
      }
      if (!columns.any((column) => column['name'] == 'contributor_role')) {
        _db.execute('ALTER TABLE $table ADD COLUMN contributor_role TEXT');
      }
    }
    _db.execute('''CREATE TABLE IF NOT EXISTS answer_attachments (
      id INTEGER PRIMARY KEY,
      answer_id INTEGER NOT NULL REFERENCES answers(id),
      filename TEXT NOT NULL,
      content BLOB NOT NULL,
      created_by TEXT NOT NULL,
      created_at TEXT NOT NULL
    )''');
    if (!_db
        .select('PRAGMA table_info(answer_attachments)')
        .any((c) => c['name'] == 'description')) {
      _db.execute(
        "ALTER TABLE answer_attachments ADD COLUMN description TEXT NOT NULL DEFAULT ''",
      );
    }
    _db.execute('''CREATE TABLE IF NOT EXISTS answer_evidence_links (
      id INTEGER PRIMARY KEY, answer_id INTEGER NOT NULL REFERENCES answers(id),
      url TEXT NOT NULL, description TEXT NOT NULL, created_by TEXT NOT NULL, created_at TEXT NOT NULL
    )''');
  }

  final Database _db;

  int addAttachment({
    required int evaluationId,
    required int itemId,
    required String filename,
    required Uint8List content,
    required String createdBy,
    String description = '',
  }) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final rows = _db.select(
        '''SELECT a.id, e.status FROM answers a
        JOIN evaluations e ON e.id = a.evaluation_id
        WHERE a.evaluation_id = ? AND a.item_id = ?''',
        [evaluationId, itemId],
      );
      if (rows.isEmpty) throw ArgumentError('Guarde primero la respuesta.');
      if (rows.single['status'] != 'in_progress')
        throw StateError('Evaluación cerrada.');
      final now = DateTime.now().toUtc().toIso8601String();
      _db.execute(
        'INSERT INTO answer_attachments (answer_id, filename, content, created_by, created_at, description) VALUES (?, ?, ?, ?, ?, ?)',
        [
          rows.single['id'],
          filename,
          content,
          createdBy,
          now,
          description.trim(),
        ],
      );
      final id =
          _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
      final score = calculateStoredScore(_db, evaluationId);
      _db.execute(
        'UPDATE evaluations SET score_percent = ?, application_state = ?, updated_at = ? WHERE id = ?',
        [score.percent, score.state.name, now, evaluationId],
      );
      _db.execute('COMMIT');
      return id;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<Map<String, Object?>> attachmentsFor(int evaluationId, int itemId) => _db
      .select(
        '''
    SELECT f.id, f.filename, f.description, f.created_by, f.created_at, length(f.content) AS size
    FROM answer_attachments f JOIN answers a ON a.id = f.answer_id
    WHERE a.evaluation_id = ? AND a.item_id = ? ORDER BY f.id
  ''',
        [evaluationId, itemId],
      )
      .map((row) => Map<String, Object?>.from(row))
      .toList();

  bool deleteAttachment(int evaluationId, int itemId, int attachmentId) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final rows = _db.select(
        '''SELECT f.id, e.status FROM answer_attachments f
        JOIN answers a ON a.id = f.answer_id JOIN evaluations e ON e.id = a.evaluation_id
        WHERE a.evaluation_id = ? AND a.item_id = ? AND f.id = ?''',
        [evaluationId, itemId, attachmentId],
      );
      if (rows.isEmpty) {
        _db.execute('ROLLBACK');
        return false;
      }
      if (rows.single['status'] != 'in_progress')
        throw StateError('Evaluación cerrada.');
      _db.execute('DELETE FROM answer_attachments WHERE id = ?', [
        attachmentId,
      ]);
      final score = calculateStoredScore(_db, evaluationId);
      _db.execute(
        'UPDATE evaluations SET score_percent = ?, application_state = ?, updated_at = ? WHERE id = ?',
        [
          score.percent,
          score.state.name,
          DateTime.now().toUtc().toIso8601String(),
          evaluationId,
        ],
      );
      _db.execute('COMMIT');
      return true;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Uint8List? attachmentContent(int evaluationId, int itemId, int attachmentId) {
    final rows = _db.select(
      '''SELECT f.content FROM answer_attachments f
      JOIN answers a ON a.id = f.answer_id WHERE a.evaluation_id = ? AND a.item_id = ? AND f.id = ?''',
      [evaluationId, itemId, attachmentId],
    );
    return rows.isEmpty ? null : rows.single['content'] as Uint8List;
  }

  bool hasAttachments(int answerId) => _db.select(
    'SELECT 1 FROM answer_attachments WHERE answer_id = ? LIMIT 1',
    [answerId],
  ).isNotEmpty;

  bool hasEvidenceLinks(int answerId) => _db.select(
    'SELECT 1 FROM answer_evidence_links WHERE answer_id = ? LIMIT 1',
    [answerId],
  ).isNotEmpty;

  List<Map<String, Object?>> evidenceLinksFor(int evaluationId, int itemId) =>
      _db
          .select(
            '''
    SELECT l.id, l.url, l.description, l.created_by, l.created_at FROM answer_evidence_links l
    JOIN answers a ON a.id = l.answer_id WHERE a.evaluation_id = ? AND a.item_id = ? ORDER BY l.id
  ''',
            [evaluationId, itemId],
          )
          .map((row) => Map<String, Object?>.from(row))
          .toList();

  int addEvidenceLink(
    int evaluationId,
    int itemId,
    String url,
    String description,
    String actor,
  ) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final rows = _db.select(
        '''SELECT a.id, e.status FROM answers a JOIN evaluations e ON e.id = a.evaluation_id
        WHERE a.evaluation_id = ? AND a.item_id = ?''',
        [evaluationId, itemId],
      );
      if (rows.isEmpty) throw ArgumentError('Guarde primero la respuesta.');
      if (rows.single['status'] != 'in_progress')
        throw StateError('Evaluación cerrada.');
      _db.execute(
        'INSERT INTO answer_evidence_links (answer_id,url,description,created_by,created_at) VALUES (?,?,?,?,?)',
        [
          rows.single['id'],
          url,
          description,
          actor,
          DateTime.now().toUtc().toIso8601String(),
        ],
      );
      final id =
          _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
      _recalculateEvidence(evaluationId);
      _db.execute('COMMIT');
      return id;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  bool deleteEvidenceLink(int evaluationId, int itemId, int linkId) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final rows = _db.select(
        '''SELECT l.id, e.status FROM answer_evidence_links l JOIN answers a ON a.id=l.answer_id
        JOIN evaluations e ON e.id=a.evaluation_id WHERE a.evaluation_id=? AND a.item_id=? AND l.id=?''',
        [evaluationId, itemId, linkId],
      );
      if (rows.isEmpty) {
        _db.execute('ROLLBACK');
        return false;
      }
      if (rows.single['status'] != 'in_progress')
        throw StateError('Evaluación cerrada.');
      _db.execute('DELETE FROM answer_evidence_links WHERE id=?', [linkId]);
      _recalculateEvidence(evaluationId);
      _db.execute('COMMIT');
      return true;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void _recalculateEvidence(int evaluationId) {
    final score = calculateStoredScore(_db, evaluationId);
    _db.execute(
      'UPDATE evaluations SET score_percent=?, application_state=?, updated_at=? WHERE id=?',
      [
        score.percent,
        score.state.name,
        DateTime.now().toUtc().toIso8601String(),
        evaluationId,
      ],
    );
  }

  List<ChecklistItem> itemsForVersion(int versionId) => _db
      .select(
        'SELECT id, checklist_version_id, code, process, question, '
        'expected_evidence, responsible_role, source, source_url, criteria_json '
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
    String improvementAction = '',
    String? contributorRole,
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
      throw ArgumentError('Explica por qué la pregunta no aplica.');
    }
    if ((value == AnswerValue.p || value == AnswerValue.nc) &&
        observation.trim().isEmpty) {
      throw ArgumentError('Describe qué falta para cumplir la pregunta.');
    }
    if (cleanEvidence != null && cleanEvidence.isNotEmpty) {
      final url = Uri.tryParse(cleanEvidence);
      if (url == null ||
          !const {'http', 'https'}.contains(url.scheme) ||
          url.host.isEmpty) {
        throw ArgumentError('La evidencia debe ser una URL HTTP o HTTPS.');
      }
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final observed = observedAt.toUtc().toIso8601String();
    final encoded = value.name.toUpperCase();
    final evidence = cleanEvidence == null || cleanEvidence.isEmpty
        ? null
        : cleanEvidence;
    final reason = value == AnswerValue.na && cleanReason?.isNotEmpty == true
        ? cleanReason
        : null;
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
            observed_at, observation, evidence_url, na_reason, updated_at, improvement_action, contributor_role)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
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
            improvementAction.trim(),
            contributorRole,
          ],
        );
        answerId =
            _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
      } else {
        answerId = existing.single['id'] as int;
        _db.execute(
          '''
          UPDATE answers SET value = ?, responsible = ?, observed_at = ?,
            observation = ?, evidence_url = ?, na_reason = ?, updated_at = ?, improvement_action = ?, contributor_role = ?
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
            improvementAction.trim(),
            contributorRole,
            answerId,
          ],
        );
      }
      _db.execute(
        '''
        INSERT INTO answer_history (answer_id, value, responsible,
          observed_at, observation, evidence_url, na_reason,
          changed_by, changed_at, improvement_action, contributor_role)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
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
          improvementAction.trim(),
          contributorRole,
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
             observation, evidence_url, na_reason, updated_at, improvement_action, contributor_role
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
               observation, evidence_url, na_reason, updated_at, improvement_action, contributor_role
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
               evidence_url, na_reason, changed_by, changed_at, improvement_action, contributor_role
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
    required this.sourceUrl,
    this.criteria = const {},
  });

  final int id;
  final int versionId;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;
  final String? sourceUrl;
  final Map<AnswerValue, String> criteria;

  factory ChecklistItem.fromRow(Row row) => ChecklistItem(
    id: row['id'] as int,
    versionId: row['checklist_version_id'] as int,
    code: row['code'] as String,
    process: row['process'] as String,
    question: row['question'] as String,
    expectedEvidence: row['expected_evidence'] as String,
    responsibleRole: row['responsible_role'] as String,
    source: row['source'] as String,
    sourceUrl: row['source_url'] as String?,
    criteria:
        (jsonDecode(row['criteria_json'] as String) as Map<String, dynamic>)
            .map(
              (key, value) =>
                  MapEntry(AnswerValue.values.byName(key), value as String),
            ),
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
    required this.improvementAction,
    this.contributorRole,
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
  final String improvementAction;
  final String? contributorRole;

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
    improvementAction: row['improvement_action'] as String,
    contributorRole: row['contributor_role'] as String?,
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
    required this.improvementAction,
    this.contributorRole,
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
  final String improvementAction;
  final String? contributorRole;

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
    improvementAction: row['improvement_action'] as String,
    contributorRole: row['contributor_role'] as String?,
  );
}

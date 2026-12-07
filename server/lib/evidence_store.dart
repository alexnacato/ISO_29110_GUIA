import 'package:sqlite3/sqlite3.dart';

import 'score_persistence.dart';

class EvidenceLink {
  const EvidenceLink({
    required this.id,
    required this.answerId,
    required this.url,
    required this.description,
    required this.createdBy,
    required this.createdAt,
  });

  final int id;
  final int answerId;
  final String url;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  factory EvidenceLink.fromRow(Row row) => EvidenceLink(
    id: row['id'] as int,
    answerId: row['answer_id'] as int,
    url: row['url'] as String,
    description: row['description'] as String,
    createdBy: row['created_by'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

/// Evidencias adicionales de una respuesta. La URL antigua sigue legible.
class EvidenceStore {
  EvidenceStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS evidences (
        id INTEGER PRIMARY KEY,
        answer_id INTEGER NOT NULL REFERENCES answers(id) ON DELETE CASCADE,
        kind TEXT NOT NULL CHECK (kind IN ('link', 'file')),
        url TEXT,
        description TEXT NOT NULL,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  final Database _db;

  List<EvidenceLink> linksForAnswer(int answerId) => _db
      .select(
        'SELECT id, answer_id, url, description, created_by, created_at '
        "FROM evidences WHERE answer_id = ? AND kind = 'link' ORDER BY id",
        [answerId],
      )
      .map(EvidenceLink.fromRow)
      .toList(growable: false);

  bool hasEvidence(int answerId) =>
      (_db.select(
            'SELECT EXISTS(SELECT 1 FROM evidences WHERE answer_id = ?) AS found',
            [answerId],
          ).single['found']
          as int) ==
      1;

  EvidenceLink addLink({
    required int evaluationId,
    required int itemId,
    required String url,
    required String description,
    required String createdBy,
  }) {
    final cleanUrl = url.trim();
    final parsed = Uri.tryParse(cleanUrl);
    final cleanDescription = description.trim();
    final cleanAuthor = createdBy.trim();
    if (parsed == null ||
        !const {'http', 'https'}.contains(parsed.scheme) ||
        parsed.host.isEmpty ||
        cleanDescription.isEmpty ||
        cleanAuthor.isEmpty) {
      throw ArgumentError(
        'Enlace, descripción y autor válidos son obligatorios.',
      );
    }
    final answerId = _writableAnswerId(evaluationId, itemId);
    final now = DateTime.now().toUtc().toIso8601String();
    late final int id;
    _db.execute('BEGIN IMMEDIATE');
    try {
      _db.execute(
        "INSERT INTO evidences (answer_id, kind, url, description, created_by, created_at) "
        "VALUES (?, 'link', ?, ?, ?, ?)",
        [answerId, cleanUrl, cleanDescription, cleanAuthor, now],
      );
      id = _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
      _updateScore(evaluationId, now);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
    return _db
        .select(
          'SELECT id, answer_id, url, description, created_by, created_at '
          'FROM evidences WHERE id = ?',
          [id],
        )
        .map(EvidenceLink.fromRow)
        .single;
  }

  void deleteLink({
    required int evaluationId,
    required int itemId,
    required int evidenceId,
  }) {
    final answerId = _writableAnswerId(evaluationId, itemId);
    final existing = _db.select(
      "SELECT id FROM evidences WHERE id = ? AND answer_id = ? AND kind = 'link'",
      [evidenceId, answerId],
    );
    if (existing.isEmpty) throw StateError('Evidencia no encontrada.');
    final now = DateTime.now().toUtc().toIso8601String();
    _db.execute('BEGIN IMMEDIATE');
    try {
      _db.execute('DELETE FROM evidences WHERE id = ?', [evidenceId]);
      _updateScore(evaluationId, now);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  int _writableAnswerId(int evaluationId, int itemId) {
    final rows = _db.select(
      'SELECT a.id, e.status FROM answers a '
      'JOIN evaluations e ON e.id = a.evaluation_id '
      'WHERE a.evaluation_id = ? AND a.item_id = ?',
      [evaluationId, itemId],
    );
    if (rows.isEmpty) throw StateError('Respuesta no encontrada.');
    if (rows.single['status'] != 'in_progress') {
      throw StateError('La evaluación ya está finalizada.');
    }
    return rows.single['id'] as int;
  }

  void _updateScore(int evaluationId, String now) {
    final score = calculateStoredScore(_db, evaluationId);
    _db.execute(
      'UPDATE evaluations SET score_percent = ?, application_state = ?, '
      'updated_at = ? WHERE id = ?',
      [score.percent, score.state.name, now, evaluationId],
    );
  }
}

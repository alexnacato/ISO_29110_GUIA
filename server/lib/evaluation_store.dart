import 'package:sqlite3/sqlite3.dart';

import 'answer_store.dart';
import 'auth_store.dart';

/// Persistencia local. Todavía no se expone por HTTP: falta la autenticación.
class EvaluationStore {
  EvaluationStore._(this._db) {
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS organizations (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        people_count INTEGER NOT NULL CHECK (people_count >= 1),
        target_profile TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS checklist_versions (
        id INTEGER PRIMARY KEY,
        part_code TEXT NOT NULL,
        version TEXT NOT NULL,
        reviewed_at TEXT,
        UNIQUE (part_code, version)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS evaluations (
        id INTEGER PRIMARY KEY,
        organization_id INTEGER NOT NULL REFERENCES organizations(id),
        checklist_version_id INTEGER NOT NULL REFERENCES checklist_versions(id),
        evaluator TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'in_progress'
          CHECK (status IN ('in_progress', 'finalized')),
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    answers = ChecklistAnswerStore(_db);
    auth = AuthStore(_db);
  }

  final Database _db;
  late final ChecklistAnswerStore answers;
  late final AuthStore auth;

  factory EvaluationStore.open(String path) =>
      EvaluationStore._(sqlite3.open(path));

  factory EvaluationStore.inMemory() =>
      EvaluationStore._(sqlite3.openInMemory());

  Organization createOrganization({
    required String name,
    required int peopleCount,
    required String targetProfile,
  }) {
    final cleanName = name.trim();
    final cleanProfile = targetProfile.trim();
    if (cleanName.isEmpty || cleanProfile.isEmpty) {
      throw ArgumentError('Nombre y perfil son obligatorios.');
    }
    if (peopleCount < 1) {
      throw RangeError.range(peopleCount, 1, null, 'peopleCount');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    _db.execute(
      'INSERT INTO organizations (name, people_count, target_profile, created_at) '
      'VALUES (?, ?, ?, ?)',
      [cleanName, peopleCount, cleanProfile, now],
    );
    return getOrganization(_lastId)!;
  }

  Organization? getOrganization(int id) {
    final rows = _db.select(
      'SELECT id, name, people_count, target_profile, created_at '
      'FROM organizations WHERE id = ?',
      [id],
    );
    return rows.isEmpty ? null : Organization.fromRow(rows.single);
  }

  List<Organization> listOrganizations() => _db
      .select(
        'SELECT id, name, people_count, target_profile, created_at '
        'FROM organizations ORDER BY name COLLATE NOCASE, id',
      )
      .map(Organization.fromRow)
      .toList(growable: false);

  List<ReviewedChecklist> reviewedChecklists() => _db
      .select('''
        SELECT c.id, c.part_code, c.version, c.reviewed_at,
               COUNT(i.id) AS item_count
        FROM checklist_versions c
        LEFT JOIN checklist_items i ON i.checklist_version_id = c.id
        WHERE c.reviewed_at IS NOT NULL
        GROUP BY c.id
        ORDER BY c.part_code, c.id DESC
      ''')
      .map(ReviewedChecklist.fromRow)
      .toList(growable: false);

  /// Registra una versión revisada en el equipo antes de habilitar evaluaciones.
  int registerReviewedChecklist({
    required String partCode,
    required String version,
    required DateTime reviewedAt,
    required List<ChecklistItemDraft> items,
  }) {
    if (partCode.trim().isEmpty || version.trim().isEmpty) {
      throw ArgumentError('Código y versión son obligatorios.');
    }
    if (items.isEmpty ||
        items.any(
          (item) =>
              item.code.trim().isEmpty ||
              item.question.trim().isEmpty ||
              item.source.trim().isEmpty,
        )) {
      throw ArgumentError(
        'La lista revisada requiere ítems con ID, pregunta y fuente.',
      );
    }
    _db.execute('BEGIN IMMEDIATE');
    try {
      _db.execute(
        'INSERT INTO checklist_versions (part_code, version, reviewed_at) '
        'VALUES (?, ?, ?)',
        [partCode.trim(), version.trim(), reviewedAt.toUtc().toIso8601String()],
      );
      final versionId = _lastId;
      for (final item in items) {
        _db.execute(
          '''
          INSERT INTO checklist_items (checklist_version_id, code, process,
            question, expected_evidence, responsible_role, source)
          VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
          [
            versionId,
            item.code.trim(),
            item.process.trim(),
            item.question.trim(),
            item.expectedEvidence.trim(),
            item.responsibleRole.trim(),
            item.source.trim(),
          ],
        );
      }
      _db.execute('COMMIT');
      return versionId;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Evaluation createEvaluation({
    required int organizationId,
    required int checklistVersionId,
    required String evaluator,
  }) {
    final cleanEvaluator = evaluator.trim();
    if (cleanEvaluator.isEmpty) {
      throw ArgumentError('El evaluador es obligatorio.');
    }
    if (getOrganization(organizationId) == null) {
      throw ArgumentError.value(organizationId, 'organizationId');
    }
    final checklist = _db.select(
      'SELECT reviewed_at FROM checklist_versions WHERE id = ?',
      [checklistVersionId],
    );
    if (checklist.isEmpty || checklist.single['reviewed_at'] == null) {
      throw StateError('La lista debe estar revisada antes de evaluar.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    _db.execute(
      'INSERT INTO evaluations '
      '(organization_id, checklist_version_id, evaluator, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?)',
      [organizationId, checklistVersionId, cleanEvaluator, now, now],
    );
    return getEvaluation(_lastId)!;
  }

  Evaluation? getEvaluation(int id) {
    final rows = _db.select(
      '''
      SELECT e.id, e.organization_id, e.checklist_version_id,
             c.part_code, c.version, e.evaluator, e.status,
             e.created_at, e.updated_at
      FROM evaluations e
      JOIN checklist_versions c ON c.id = e.checklist_version_id
      WHERE e.id = ?
    ''',
      [id],
    );
    return rows.isEmpty ? null : Evaluation.fromRow(rows.single);
  }

  List<Evaluation> evaluationsForOrganization(int organizationId) => _db
      .select(
        '''
        SELECT e.id, e.organization_id, e.checklist_version_id,
               c.part_code, c.version, e.evaluator, e.status,
               e.created_at, e.updated_at
        FROM evaluations e
        JOIN checklist_versions c ON c.id = e.checklist_version_id
        WHERE e.organization_id = ? ORDER BY e.created_at DESC, e.id DESC
      ''',
        [organizationId],
      )
      .map(Evaluation.fromRow)
      .toList(growable: false);

  int get _lastId =>
      _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;

  void close() => _db.close();
}

class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.peopleCount,
    required this.targetProfile,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int peopleCount;
  final String targetProfile;
  final DateTime createdAt;

  /// El registro se conserva; la interfaz advierte que supera una VSE.
  bool get exceedsVseSize => peopleCount > 25;

  factory Organization.fromRow(Row row) => Organization(
    id: row['id'] as int,
    name: row['name'] as String,
    peopleCount: row['people_count'] as int,
    targetProfile: row['target_profile'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

class ReviewedChecklist {
  const ReviewedChecklist({
    required this.id,
    required this.partCode,
    required this.version,
    required this.reviewedAt,
    required this.itemCount,
  });

  final int id;
  final String partCode;
  final String version;
  final DateTime reviewedAt;
  final int itemCount;

  factory ReviewedChecklist.fromRow(Row row) => ReviewedChecklist(
    id: row['id'] as int,
    partCode: row['part_code'] as String,
    version: row['version'] as String,
    reviewedAt: DateTime.parse(row['reviewed_at'] as String),
    itemCount: row['item_count'] as int,
  );
}

class Evaluation {
  const Evaluation({
    required this.id,
    required this.organizationId,
    required this.checklistVersionId,
    required this.partCode,
    required this.listVersion,
    required this.evaluator,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int organizationId;
  final int checklistVersionId;
  final String partCode;
  final String listVersion;
  final String evaluator;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Evaluation.fromRow(Row row) => Evaluation(
    id: row['id'] as int,
    organizationId: row['organization_id'] as int,
    checklistVersionId: row['checklist_version_id'] as int,
    partCode: row['part_code'] as String,
    listVersion: row['version'] as String,
    evaluator: row['evaluator'] as String,
    status: row['status'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    updatedAt: DateTime.parse(row['updated_at'] as String),
  );
}

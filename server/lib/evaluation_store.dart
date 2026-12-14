import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import 'answer_store.dart';
import 'auth_store.dart';
import 'basic_checklist_original.dart';
import 'library_store.dart';
import 'project_team.dart';
import 'score_persistence.dart';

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
        score_percent REAL,
        application_state TEXT,
        finalized_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    _ensureEvaluationColumn('score_percent', 'REAL');
    _ensureEvaluationColumn('application_state', 'TEXT');
    _ensureEvaluationColumn('finalized_at', 'TEXT');
    answers = ChecklistAnswerStore(_db);
    auth = AuthStore(_db);
    teams = ProjectTeam(_db);
    library = LibraryStore(_db);
    _db.execute('''
      CREATE TABLE IF NOT EXISTS active_checklists (
        part_code TEXT PRIMARY KEY,
        version_id INTEGER NOT NULL REFERENCES checklist_versions(id)
      )
    ''');
    _backfillScores();
  }

  final Database _db;
  late final ChecklistAnswerStore answers;
  late final AuthStore auth;
  late final ProjectTeam teams;
  late final LibraryStore library;

  void _ensureEvaluationColumn(String name, String type) {
    final existing = _db
        .select('PRAGMA table_info(evaluations)')
        .map((row) => row['name'] as String)
        .toSet();
    if (!existing.contains(name)) {
      _db.execute('ALTER TABLE evaluations ADD COLUMN $name $type');
    }
  }

  void _backfillScores() {
    final ids = _db
        .select('SELECT id FROM evaluations WHERE application_state IS NULL')
        .map((row) => row['id'] as int)
        .toList(growable: false);
    if (ids.isEmpty) return;
    _db.execute('BEGIN IMMEDIATE');
    try {
      for (final id in ids) {
        final score = calculateStoredScore(_db, id);
        _db.execute(
          'UPDATE evaluations SET score_percent = ?, application_state = ? '
          'WHERE id = ?',
          [score.percent, score.state.name, id],
        );
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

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

  List<ReviewedChecklist> availableChecklists() => _db
      .select('''
    SELECT c.id, c.part_code, c.version, c.reviewed_at, COUNT(i.id) AS item_count
    FROM checklist_versions c LEFT JOIN checklist_items i ON i.checklist_version_id = c.id
    WHERE c.reviewed_at IS NOT NULL OR c.version LIKE 'preliminar-%'
    GROUP BY c.id ORDER BY c.part_code, c.id DESC
  ''')
      .map(ReviewedChecklist.fromRow)
      .toList(growable: false);

  /// Una única lista para nuevas evaluaciones por parte. El Perfil Básico usa
  /// la lista académica más detallada, aún pendiente de contraste normativo.
  /// En las demás partes se prioriza la revisión interna, si existe.
  List<ReviewedChecklist> currentChecklists() {
    final grouped = <String, List<ReviewedChecklist>>{};
    for (final list in availableChecklists()) {
      if (!library.canEvaluate(list.partCode)) continue;
      (grouped[list.partCode] ??= []).add(list);
    }
    final active = {
      for (final row in _db.select('SELECT * FROM active_checklists'))
        row['part_code'] as String: row['version_id'] as int,
    };
    return grouped.values
        .map<ReviewedChecklist?>((all) {
          final selected = all
              .where((list) => list.id == active[list.partCode])
              .firstOrNull;
          if (selected != null) return selected;
          final lists = all
              .where((list) => !list.version.startsWith('preliminar-admin-'))
              .toList();
          if (lists.isEmpty) return null;
          if (lists.first.partCode == '29110-5-1-2') {
            final basic =
                lists
                    .where((list) => list.version == currentBasicDraftVersion)
                    .firstOrNull ??
                lists
                    .where((list) => list.version == legacyBasicDraftVersion)
                    .firstOrNull;
            if (basic != null) return basic;
          }
          return lists.where(_isReviewed).firstOrNull ?? lists.first;
        })
        .whereType<ReviewedChecklist>()
        .toList(growable: false);
  }

  bool activateChecklist(int id) {
    final list = availableChecklists()
        .where((list) => list.id == id)
        .firstOrNull;
    if (list == null ||
        list.itemCount == 0 ||
        !library.canEvaluate(list.partCode))
      return false;
    _db.execute(
      '''
      INSERT INTO active_checklists VALUES (?, ?)
      ON CONFLICT(part_code) DO UPDATE SET version_id = excluded.version_id
    ''',
      [list.partCode, id],
    );
    return true;
  }

  static bool _isReviewed(ReviewedChecklist list) =>
      list.reviewedAt != null && !list.version.startsWith('preliminar-');

  /// Las versiones anteriores permanecen disponibles para el historial.
  List<ReviewedChecklist> evaluationChoices() => currentChecklists();

  /// Catálogo administrable. Cada versión conserva sus ítems, incluso si ya
  /// existen evaluaciones que la usan.
  List<Map<String, Object?>> catalogForAdministration() => _db
      .select('''
        SELECT c.id, c.part_code, c.version, c.reviewed_at,
               COUNT(i.id) AS item_count
        FROM checklist_versions c LEFT JOIN checklist_items i
          ON i.checklist_version_id = c.id
        GROUP BY c.id ORDER BY c.part_code, c.id DESC
      ''')
      .map((row) {
        final versionId = row['id'] as int;
        return <String, Object?>{
          'id': versionId,
          'partCode': row['part_code'],
          'version': row['version'],
          'reviewedAt': row['reviewed_at'],
          'itemCount': row['item_count'],
          'sections': answers
              .itemsForVersion(versionId)
              .map(
                (item) => {
                  'code': item.code,
                  'section': item.process,
                  'question': item.question,
                  'expectedEvidence': item.expectedEvidence,
                  'responsibleRole': item.responsibleRole,
                  'source': item.source,
                  'sourceUrl': item.sourceUrl,
                  'criteria': item.criteria.map(
                    (value, text) => MapEntry(value.name.toUpperCase(), text),
                  ),
                },
              )
              .toList(growable: false),
        };
      })
      .toList(growable: false);

  /// Registra una versión revisada en el equipo antes de habilitar evaluaciones.
  int registerReviewedChecklist({
    required String partCode,
    required String version,
    required DateTime? reviewedAt,
    required List<ChecklistItemDraft> items,
  }) {
    if (partCode.trim().isEmpty || version.trim().isEmpty) {
      throw ArgumentError('Código y versión son obligatorios.');
    }
    if (reviewedAt == null && !version.startsWith('preliminar-')) {
      throw ArgumentError(
        'Una lista sin revisión debe identificarse como preliminar.',
      );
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
        [
          partCode.trim(),
          version.trim(),
          reviewedAt?.toUtc().toIso8601String(),
        ],
      );
      final versionId = _lastId;
      for (final item in items) {
        _db.execute(
          '''
          INSERT INTO checklist_items (checklist_version_id, code, process,
            question, expected_evidence, responsible_role, source, source_url, criteria_json)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
          [
            versionId,
            item.code.trim(),
            item.process.trim(),
            item.question.trim(),
            item.expectedEvidence.trim(),
            item.responsibleRole.trim(),
            item.source.trim(),
            item.sourceUrl?.trim(),
            jsonEncode(
              item.criteria.map((value, text) => MapEntry(value.name, text)),
            ),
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
      'SELECT reviewed_at, version FROM checklist_versions WHERE id = ?',
      [checklistVersionId],
    );
    if (checklist.isEmpty ||
        (checklist.single['reviewed_at'] == null &&
            !(checklist.single['version'] as String).startsWith(
              'preliminar-',
            ))) {
      throw StateError('La lista debe estar revisada antes de evaluar.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    _db.execute(
      'INSERT INTO evaluations '
      '(organization_id, checklist_version_id, evaluator, score_percent, '
      'application_state, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        organizationId,
        checklistVersionId,
        cleanEvaluator,
        0,
        'notStarted',
        now,
        now,
      ],
    );
    return getEvaluation(_lastId)!;
  }

  Evaluation finalizeEvaluation(int id) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final evaluation = getEvaluation(id);
      if (evaluation == null) throw ArgumentError.value(id, 'id');
      if (evaluation.status != 'in_progress') {
        throw StateError('La evaluación ya está finalizada.');
      }
      final score = calculateStoredScore(_db, id);
      final now = DateTime.now().toUtc().toIso8601String();
      _db.execute(
        'UPDATE evaluations SET status = ?, score_percent = ?, '
        'application_state = ?, finalized_at = ?, updated_at = ? '
        'WHERE id = ?',
        ['finalized', score.percent, score.state.name, now, now, id],
      );
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
    return getEvaluation(id)!;
  }

  Evaluation? getEvaluation(int id) {
    final rows = _db.select(
      '''
      SELECT e.id, e.organization_id, e.checklist_version_id,
             c.part_code, c.version, e.evaluator, e.status,
             e.score_percent, e.application_state, e.finalized_at,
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
               e.score_percent, e.application_state, e.finalized_at,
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
  final DateTime? reviewedAt;
  final int itemCount;

  factory ReviewedChecklist.fromRow(Row row) => ReviewedChecklist(
    id: row['id'] as int,
    partCode: row['part_code'] as String,
    version: row['version'] as String,
    reviewedAt: row['reviewed_at'] == null
        ? null
        : DateTime.parse(row['reviewed_at'] as String),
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
    required this.scorePercent,
    required this.applicationState,
    required this.finalizedAt,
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
  final double? scorePercent;
  final String? applicationState;
  final DateTime? finalizedAt;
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
    scorePercent: (row['score_percent'] as num?)?.toDouble(),
    applicationState: row['application_state'] as String?,
    finalizedAt: row['finalized_at'] == null
        ? null
        : DateTime.parse(row['finalized_at'] as String),
    createdAt: DateTime.parse(row['created_at'] as String),
    updatedAt: DateTime.parse(row['updated_at'] as String),
  );
}

import 'package:sqlite3/sqlite3.dart';

class ImprovementGap {
  const ImprovementGap({
    required this.itemId,
    required this.code,
    required this.process,
    required this.question,
    required this.expectedEvidence,
    required this.value,
    required this.observation,
    required this.responsible,
    this.action,
  });

  final int itemId;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String value;
  final String observation;
  final String responsible;
  final ImprovementAction? action;
}

class ImprovementAction {
  const ImprovementAction({
    required this.description,
    required this.owner,
    required this.dueAt,
    required this.updatedBy,
    required this.updatedAt,
  });

  final String description;
  final String owner;
  final String dueAt;
  final String updatedBy;
  final DateTime updatedAt;
}

class ImprovementStore {
  ImprovementStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS improvement_actions (
        evaluation_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        owner TEXT NOT NULL,
        due_at TEXT NOT NULL,
        updated_by TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (evaluation_id, item_id),
        FOREIGN KEY (evaluation_id, item_id)
          REFERENCES answers(evaluation_id, item_id)
      )
    ''');
  }

  final Database _db;

  List<ImprovementGap> gapsForEvaluation(int evaluationId) => _db
      .select(
        '''
        SELECT i.id AS item_id, i.code, i.process, i.question,
               i.expected_evidence, a.value, a.observation, a.responsible,
               m.description, m.owner, m.due_at, m.updated_by, m.updated_at
        FROM answers a
        JOIN checklist_items i ON i.id = a.item_id
        LEFT JOIN improvement_actions m
          ON m.evaluation_id = a.evaluation_id AND m.item_id = a.item_id
        WHERE a.evaluation_id = ? AND a.value IN ('P', 'NC')
        ORDER BY i.id
      ''',
        [evaluationId],
      )
      .map(
        (row) => ImprovementGap(
          itemId: row['item_id'] as int,
          code: row['code'] as String,
          process: row['process'] as String,
          question: row['question'] as String,
          expectedEvidence: row['expected_evidence'] as String,
          value: row['value'] as String,
          observation: row['observation'] as String,
          responsible: row['responsible'] as String,
          action: row['description'] == null
              ? null
              : ImprovementAction(
                  description: row['description'] as String,
                  owner: row['owner'] as String,
                  dueAt: row['due_at'] as String,
                  updatedBy: row['updated_by'] as String,
                  updatedAt: DateTime.parse(row['updated_at'] as String),
                ),
        ),
      )
      .toList(growable: false);

  ImprovementGap saveAction({
    required int evaluationId,
    required int itemId,
    required String description,
    required String owner,
    required String dueAt,
    required String updatedBy,
  }) {
    final cleanDescription = description.trim();
    final cleanOwner = owner.trim();
    final cleanAuthor = updatedBy.trim();
    if (cleanDescription.isEmpty ||
        cleanDescription.length > 2000 ||
        cleanOwner.isEmpty ||
        cleanOwner.length > 120 ||
        cleanAuthor.isEmpty ||
        !_validDate(dueAt)) {
      throw ArgumentError(
        'Acción, responsable y fecha válidos son obligatorios.',
      );
    }
    final gap = _db.select(
      "SELECT 1 FROM answers WHERE evaluation_id = ? AND item_id = ? AND value IN ('P', 'NC')",
      [evaluationId, itemId],
    );
    if (gap.isEmpty) throw StateError('La respuesta no es una brecha P/NC.');
    _db.execute(
      '''
      INSERT INTO improvement_actions
        (evaluation_id, item_id, description, owner, due_at, updated_by, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(evaluation_id, item_id) DO UPDATE SET
        description = excluded.description,
        owner = excluded.owner,
        due_at = excluded.due_at,
        updated_by = excluded.updated_by,
        updated_at = excluded.updated_at
    ''',
      [
        evaluationId,
        itemId,
        cleanDescription,
        cleanOwner,
        dueAt,
        cleanAuthor,
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
    return gapsForEvaluation(evaluationId)
        .firstWhere((item) => item.itemId == itemId);
  }

  bool _validDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value);
    return parsed != null &&
        parsed.year == int.parse(value.substring(0, 4)) &&
        parsed.month == int.parse(value.substring(5, 7)) &&
        parsed.day == int.parse(value.substring(8, 10));
  }
}

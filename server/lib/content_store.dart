import 'package:sqlite3/sqlite3.dart';

/// Contenido editable; las listas publicadas quedan como versiones inmutables
/// para que las evaluaciones históricas conserven sus ítems.
class ContentStore {
  ContentStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS content_families (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE,
        description TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0, 1))
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS content_parts (
        id INTEGER PRIMARY KEY,
        family_id INTEGER NOT NULL REFERENCES content_families(id),
        code TEXT NOT NULL COLLATE NOCASE UNIQUE,
        title TEXT NOT NULL,
        group_name TEXT NOT NULL,
        edition TEXT NOT NULL,
        introduction TEXT NOT NULL,
        purpose TEXT NOT NULL,
        audience TEXT NOT NULL,
        profiles TEXT NOT NULL,
        content TEXT NOT NULL,
        relationships TEXT NOT NULL,
        citation TEXT NOT NULL,
        source_url TEXT NOT NULL,
        consulted_on TEXT NOT NULL,
        access TEXT NOT NULL CHECK(access IN ('free','paid','institutional')),
        active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0, 1))
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS content_sections (
        id INTEGER PRIMARY KEY,
        part_id INTEGER NOT NULL REFERENCES content_parts(id) ON DELETE CASCADE,
        code TEXT NOT NULL COLLATE NOCASE,
        name TEXT NOT NULL,
        process TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0, 1)),
        UNIQUE(part_id, code)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS content_items (
        id INTEGER PRIMARY KEY,
        part_id INTEGER NOT NULL REFERENCES content_parts(id) ON DELETE CASCADE,
        section_id INTEGER NOT NULL REFERENCES content_sections(id) ON DELETE CASCADE,
        code TEXT NOT NULL COLLATE NOCASE,
        question TEXT NOT NULL,
        expected_evidence TEXT NOT NULL,
        responsible_role TEXT NOT NULL,
        source TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0, 1)),
        UNIQUE(part_id, code)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS content_events (
        id INTEGER PRIMARY KEY,
        entity TEXT NOT NULL,
        entity_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        changed_by TEXT NOT NULL,
        changed_at TEXT NOT NULL
      )
    ''');
    _db.execute(
      "INSERT OR IGNORE INTO content_families(id,name,description) "
      "VALUES (1,'ISO/IEC 29110','Familia para entidades muy pequeñas')",
    );
  }

  final Database _db;

  List<Map<String, Object?>> families() => _db
      .select('SELECT * FROM content_families ORDER BY name')
      .map(_family)
      .toList(growable: false);

  List<Map<String, Object?>> parts() => _db
      .select('SELECT * FROM content_parts ORDER BY family_id, code')
      .map(_part)
      .toList(growable: false);

  List<Map<String, Object?>> sections(int partId) => _db
      .select(
        'SELECT * FROM content_sections WHERE part_id = ? '
        'ORDER BY sort_order, id',
        [partId],
      )
      .map(_section)
      .toList(growable: false);

  List<Map<String, Object?>> items(int sectionId) => _db
      .select('SELECT * FROM content_items WHERE section_id = ? ORDER BY id', [
        sectionId,
      ])
      .map(_item)
      .toList(growable: false);

  Map<String, Object?>? part(int id) =>
      _one('SELECT * FROM content_parts WHERE id = ?', [id], _part);

  Map<String, Object?>? section(int id) =>
      _one('SELECT * FROM content_sections WHERE id = ?', [id], _section);

  Map<String, Object?>? item(int id) =>
      _one('SELECT * FROM content_items WHERE id = ?', [id], _item);

  Map<String, Object?> createFamily(Map<String, dynamic> data, String actor) {
    final name = _text(data, 'name', 120);
    final description = _text(data, 'description', 1000);
    return _change('family', 'create', actor, () {
      _db.execute(
        'INSERT INTO content_families(name,description) VALUES (?,?)',
        [name, description],
      );
      final id = _lastId;
      return (
        id,
        _family(
          _db.select('SELECT * FROM content_families WHERE id = ?', [
            id,
          ]).single,
        ),
      );
    });
  }

  Map<String, Object?> updateFamily(
    int id,
    Map<String, dynamic> data,
    String actor,
  ) {
    final name = _text(data, 'name', 120);
    final description = _text(data, 'description', 1000);
    final active = _active(data);
    return _change('family', 'update', actor, () {
      if (_db.select('SELECT id FROM content_families WHERE id = ?', [
        id,
      ]).isEmpty) {
        throw StateError('Familia no encontrada.');
      }
      _db.execute(
        'UPDATE content_families SET name=?,description=?,active=? '
        'WHERE id=?',
        [name, description, active, id],
      );
      return (
        id,
        _family(
          _db.select('SELECT * FROM content_families WHERE id = ?', [
            id,
          ]).single,
        ),
      );
    });
  }

  void deleteFamily(int id, String actor) {
    _change('family', 'delete', actor, () {
      if (id == 1 ||
          _db.select(
            'SELECT 1 FROM content_parts WHERE family_id = ? LIMIT 1',
            [id],
          ).isNotEmpty) {
        throw StateError('La familia contiene normas; desactívala.');
      }
      if (_db.select('SELECT id FROM content_families WHERE id = ?', [
        id,
      ]).isEmpty) {
        throw StateError('Familia no encontrada.');
      }
      _db.execute('DELETE FROM content_families WHERE id = ?', [id]);
      return (id, null);
    });
  }

  Map<String, Object?> createPart(Map<String, dynamic> data, String actor) {
    final values = _partValues(data);
    return _change('part', 'create', actor, () {
      _requireFamily(values[0] as int);
      _db.execute(
        'INSERT INTO content_parts(family_id,code,title,group_name,edition,'
        'introduction,purpose,audience,profiles,content,relationships,'
        'citation,source_url,consulted_on,access,active) '
        'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
        values,
      );
      final id = _lastId;
      return (id, part(id)!);
    });
  }

  Map<String, Object?> updatePart(
    int id,
    Map<String, dynamic> data,
    String actor,
  ) {
    final values = _partValues(data);
    return _change('part', 'update', actor, () {
      final current = part(id);
      if (current == null) throw StateError('Norma no encontrada.');
      if (current['code'] != values[1] &&
          _db.select(
            'SELECT 1 FROM evaluations e JOIN checklist_versions c '
            'ON c.id=e.checklist_version_id WHERE c.part_code=? LIMIT 1',
            [current['code']],
          ).isNotEmpty) {
        throw StateError(
          'No se puede cambiar el código de una norma evaluada.',
        );
      }
      _requireFamily(values[0] as int);
      _db.execute(
        'UPDATE content_parts SET family_id=?,code=?,title=?,group_name=?,'
        'edition=?,introduction=?,purpose=?,audience=?,profiles=?,content=?,'
        'relationships=?,citation=?,source_url=?,consulted_on=?,access=?,'
        'active=? WHERE id=?',
        [...values, id],
      );
      return (id, part(id)!);
    });
  }

  void deletePart(int id, String actor) {
    _change('part', 'delete', actor, () {
      final value = part(id);
      if (value == null) throw StateError('Norma no encontrada.');
      final used = _db.select(
        'SELECT 1 FROM evaluations e JOIN checklist_versions c '
        'ON c.id=e.checklist_version_id WHERE c.part_code=? LIMIT 1',
        [value['code']],
      ).isNotEmpty;
      if (used) throw StateError('Norma evaluada; desactívala.');
      _db.execute('DELETE FROM content_parts WHERE id = ?', [id]);
      return (id, null);
    });
  }

  Map<String, Object?> createSection(
    int partId,
    Map<String, dynamic> data,
    String actor,
  ) {
    final values = _sectionValues(data);
    return _change('section', 'create', actor, () {
      if (part(partId) == null) throw StateError('Norma no encontrada.');
      _db.execute(
        'INSERT INTO content_sections(part_id,code,name,process,sort_order,active) '
        'VALUES (?,?,?,?,?,?)',
        [partId, ...values],
      );
      final id = _lastId;
      return (id, section(id)!);
    });
  }

  Map<String, Object?> updateSection(
    int id,
    Map<String, dynamic> data,
    String actor,
  ) {
    final values = _sectionValues(data);
    return _change('section', 'update', actor, () {
      if (section(id) == null) throw StateError('Apartado no encontrado.');
      _db.execute(
        'UPDATE content_sections SET code=?,name=?,process=?,'
        'sort_order=?,active=? WHERE id=?',
        [...values, id],
      );
      return (id, section(id)!);
    });
  }

  void deleteSection(int id, String actor) {
    _change('section', 'delete', actor, () {
      final value = section(id);
      if (value == null) throw StateError('Apartado no encontrado.');
      final partCode = part(value['partId'] as int)!['code'] as String;
      final codes = items(id).map((row) => row['code'] as String);
      if (codes.any((code) => _hasAnswer(partCode, code))) {
        throw StateError('Apartado con respuestas; desactívalo.');
      }
      _db.execute('DELETE FROM content_sections WHERE id = ?', [id]);
      return (id, null);
    });
  }

  Map<String, Object?> createItem(
    int sectionId,
    Map<String, dynamic> data,
    String actor,
  ) {
    final sectionValue = section(sectionId);
    if (sectionValue == null) throw StateError('Apartado no encontrado.');
    final values = _itemValues(data);
    return _change('item', 'create', actor, () {
      final partId = sectionValue['partId'] as int;
      _db.execute(
        'INSERT INTO content_items(part_id,section_id,code,question,'
        'expected_evidence,responsible_role,source,active) '
        'VALUES (?,?,?,?,?,?,?,?)',
        [partId, sectionId, ...values],
      );
      final id = _lastId;
      return (id, item(id)!);
    });
  }

  Map<String, Object?> updateItem(
    int id,
    Map<String, dynamic> data,
    String actor,
  ) {
    final values = _itemValues(data);
    return _change('item', 'update', actor, () {
      if (item(id) == null) throw StateError('Ítem no encontrado.');
      _db.execute(
        'UPDATE content_items SET code=?,question=?,'
        'expected_evidence=?,responsible_role=?,source=?,active=? '
        'WHERE id=?',
        [...values, id],
      );
      return (id, item(id)!);
    });
  }

  void deleteItem(int id, String actor) {
    _change('item', 'delete', actor, () {
      final value = item(id);
      if (value == null) throw StateError('Ítem no encontrado.');
      final partCode = part(value['partId'] as int)!['code'] as String;
      if (_hasAnswer(partCode, value['code'] as String)) {
        throw StateError('Ítem con respuestas; desactívalo.');
      }
      _db.execute('DELETE FROM content_items WHERE id = ?', [id]);
      return (id, null);
    });
  }

  List<Map<String, Object?>> publishItems(int partId) {
    final value = part(partId);
    if (value == null || value['active'] != true) {
      throw StateError('Norma activa requerida.');
    }
    final rows = <Map<String, Object?>>[];
    for (final sectionValue in sections(
      partId,
    ).where((row) => row['active'] == true)) {
      for (final itemValue in items(
        sectionValue['id'] as int,
      ).where((row) => row['active'] == true)) {
        rows.add({...itemValue, 'process': sectionValue['process']});
      }
    }
    if (rows.isEmpty)
      throw StateError('Se requiere un apartado con ítems activos.');
    return rows;
  }

  int publishChecklist(int partId, String actor) {
    if (actor.trim().isEmpty) throw ArgumentError('Autor obligatorio.');
    _db.execute('BEGIN IMMEDIATE');
    try {
      final value = part(partId);
      final rows = publishItems(partId);
      final now = DateTime.now().toUtc().toIso8601String();
      _db.execute(
        'INSERT INTO checklist_versions(part_code,version,reviewed_at) '
        'VALUES (?,?,?)',
        [value!['code'], 'M7-${DateTime.now().microsecondsSinceEpoch}', now],
      );
      final versionId = _lastId;
      for (final row in rows) {
        _db.execute(
          'INSERT INTO checklist_items(checklist_version_id,code,'
          'process,question,expected_evidence,responsible_role,source) '
          'VALUES (?,?,?,?,?,?,?)',
          [
            versionId,
            row['code'],
            row['process'],
            row['question'],
            row['expectedEvidence'],
            row['responsibleRole'],
            row['source'],
          ],
        );
      }
      _db.execute(
        'INSERT INTO content_events(entity,entity_id,action,'
        'changed_by,changed_at) VALUES (?,?,?,?,?)',
        ['part', partId, 'publish', actor, now],
      );
      _db.execute('COMMIT');
      return versionId;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  bool _hasAnswer(String partCode, String itemCode) => _db.select(
    'SELECT 1 FROM answers a JOIN checklist_items i ON i.id=a.item_id '
    'JOIN checklist_versions c ON c.id=i.checklist_version_id '
    'WHERE c.part_code=? AND i.code=? LIMIT 1',
    [partCode, itemCode],
  ).isNotEmpty;

  void _requireFamily(int id) {
    if (_db.select('SELECT id FROM content_families WHERE id=?', [
      id,
    ]).isEmpty) {
      throw StateError('Familia no encontrada.');
    }
  }

  List<Object?> _partValues(Map<String, dynamic> data) {
    final familyId = data['familyId'];
    if (familyId is! int || familyId < 1)
      throw ArgumentError('Familia inválida.');
    final url = _text(data, 'sourceUrl', 1000);
    final parsed = Uri.tryParse(url);
    if (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty) {
      throw ArgumentError('La fuente debe ser HTTPS.');
    }
    final access = _text(data, 'access', 20);
    if (!const {'free', 'paid', 'institutional'}.contains(access)) {
      throw ArgumentError('Tipo de acceso inválido.');
    }
    final consulted = _text(data, 'consultedOn', 10);
    final date = DateTime.tryParse(consulted);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(consulted) ||
        date == null ||
        date.year != int.parse(consulted.substring(0, 4)) ||
        date.month != int.parse(consulted.substring(5, 7)) ||
        date.day != int.parse(consulted.substring(8, 10))) {
      throw ArgumentError('Fecha de consulta inválida.');
    }
    return [
      familyId,
      _text(data, 'code', 80),
      _text(data, 'title', 200),
      _text(data, 'group', 100),
      _text(data, 'edition', 100),
      _text(data, 'introduction', 2000),
      _text(data, 'purpose', 2000),
      _text(data, 'audience', 1000),
      _text(data, 'profiles', 1000),
      _text(data, 'content', 4000),
      _text(data, 'relationships', 2000),
      _text(data, 'citation', 1000),
      url,
      consulted,
      access,
      _active(data),
    ];
  }

  List<Object?> _sectionValues(Map<String, dynamic> data) {
    final order = data['sortOrder'];
    if (order is! int || order < 0) throw ArgumentError('Orden inválido.');
    return [
      _text(data, 'code', 80),
      _text(data, 'name', 200),
      _text(data, 'process', 80),
      order,
      _active(data),
    ];
  }

  List<Object?> _itemValues(Map<String, dynamic> data) => [
    _text(data, 'code', 80),
    _text(data, 'question', 2000),
    _text(data, 'expectedEvidence', 2000),
    _text(data, 'responsibleRole', 200),
    _text(data, 'source', 1000),
    _active(data),
  ];

  String _text(Map<String, dynamic> data, String key, int max) {
    final value = data[key];
    if (value is! String || value.trim().isEmpty || value.trim().length > max) {
      throw ArgumentError(
        '$key es obligatorio y debe tener hasta $max caracteres.',
      );
    }
    return value.trim();
  }

  int _active(Map<String, dynamic> data) {
    final value = data['active'];
    if (value is! bool) throw ArgumentError('Estado activo inválido.');
    return value ? 1 : 0;
  }

  T _change<T>(
    String entity,
    String action,
    String actor,
    (int, T) Function() operation,
  ) {
    if (actor.trim().isEmpty) throw ArgumentError('Autor obligatorio.');
    _db.execute('BEGIN IMMEDIATE');
    try {
      final (id, result) = operation();
      _db.execute(
        'INSERT INTO content_events(entity,entity_id,action,'
        'changed_by,changed_at) VALUES (?,?,?,?,?)',
        [entity, id, action, actor, DateTime.now().toUtc().toIso8601String()],
      );
      _db.execute('COMMIT');
      return result;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  T? _one<T>(String sql, List<Object?> args, T Function(Row) parse) {
    final rows = _db.select(sql, args);
    return rows.isEmpty ? null : parse(rows.single);
  }

  int get _lastId =>
      _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;

  Map<String, Object?> _family(Row row) => {
    'id': row['id'] as int,
    'name': row['name'] as String,
    'description': row['description'] as String,
    'active': row['active'] == 1,
  };

  Map<String, Object?> _part(Row row) => {
    'id': row['id'] as int,
    'familyId': row['family_id'] as int,
    'code': row['code'] as String,
    'title': row['title'] as String,
    'group': row['group_name'] as String,
    'edition': row['edition'] as String,
    'introduction': row['introduction'] as String,
    'purpose': row['purpose'] as String,
    'audience': row['audience'] as String,
    'profiles': row['profiles'] as String,
    'content': row['content'] as String,
    'relationships': row['relationships'] as String,
    'citation': row['citation'] as String,
    'sourceUrl': row['source_url'] as String,
    'consultedOn': row['consulted_on'] as String,
    'access': row['access'] as String,
    'active': row['active'] == 1,
  };

  Map<String, Object?> _section(Row row) => {
    'id': row['id'] as int,
    'partId': row['part_id'] as int,
    'code': row['code'] as String,
    'name': row['name'] as String,
    'process': row['process'] as String,
    'sortOrder': row['sort_order'] as int,
    'active': row['active'] == 1,
  };

  Map<String, Object?> _item(Row row) => {
    'id': row['id'] as int,
    'partId': row['part_id'] as int,
    'sectionId': row['section_id'] as int,
    'code': row['code'] as String,
    'question': row['question'] as String,
    'expectedEvidence': row['expected_evidence'] as String,
    'responsibleRole': row['responsible_role'] as String,
    'source': row['source'] as String,
    'active': row['active'] == 1,
  };
}

import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

class LibraryStore {
  LibraryStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS library_families (
        code TEXT PRIMARY KEY COLLATE NOCASE,
        name TEXT NOT NULL, archived INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE IF NOT EXISTS library_parts (
        code TEXT PRIMARY KEY COLLATE NOCASE,
        family_code TEXT NOT NULL REFERENCES library_families(code),
        data TEXT NOT NULL, archived INTEGER NOT NULL DEFAULT 0
      );
      INSERT OR IGNORE INTO library_families VALUES ('29110', 'ISO/IEC 29110', 0);
    ''');
  }

  final Database _db;

  List<Map<String, Object?>> families({required bool admin}) => [
    for (final row in _db.select(
      'SELECT * FROM library_families ORDER BY name',
    ))
      if (admin || row['archived'] == 0)
        {
          'code': row['code'],
          'name': row['name'],
          'archived': row['archived'] == 1,
        },
  ];

  List<Map<String, Object?>> parts({required bool admin}) => [
    for (final row in _db.select('''
      SELECT p.*, f.name AS family_name, f.archived AS family_archived
      FROM library_parts p JOIN library_families f ON p.family_code = f.code
      ORDER BY f.name, p.code
    '''))
      {
        'code': row['code'],
        'familyCode': row['family_code'],
        'familyName': row['family_name'],
        'archived': row['archived'] == 1 || row['family_archived'] == 1,
        if (admin) 'partArchived': row['archived'] == 1,
        if (admin || (row['archived'] == 0 && row['family_archived'] == 0))
          ...(jsonDecode(row['data'] as String) as Map<String, dynamic>),
      },
  ];

  bool canEvaluate(String partCode) => _db
      .select(
        '''
    SELECT 1 FROM library_parts p JOIN library_families f ON p.family_code = f.code
    WHERE p.code = ? AND (p.archived = 1 OR f.archived = 1)
  ''',
        [partCode],
      )
      .isEmpty;

  void saveFamily(String code, String name, bool archived) => _db.execute(
    '''
    INSERT INTO library_families VALUES (?, ?, ?)
    ON CONFLICT(code) DO UPDATE SET name = excluded.name, archived = excluded.archived
  ''',
    [code, name, archived ? 1 : 0],
  );

  void savePart(
    String code,
    String familyCode,
    Map<String, Object?> data,
    bool archived,
  ) => _db.execute(
    '''
        INSERT INTO library_parts VALUES (?, ?, ?, ?)
        ON CONFLICT(code) DO UPDATE SET family_code = excluded.family_code,
          data = excluded.data, archived = excluded.archived
      ''',
    [code, familyCode, jsonEncode(data), archived ? 1 : 0],
  );
}

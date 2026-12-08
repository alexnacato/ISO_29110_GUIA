import 'dart:io';
import 'dart:math';

import 'package:sqlite3/sqlite3.dart';

import 'score_persistence.dart';

const maxEvidenceFileBytes = 10 * 1024 * 1024;

const evidenceMediaTypes = <String, String>{
  'pdf': 'application/pdf',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
};

class StoredEvidenceFile {
  const StoredEvidenceFile({
    required this.id,
    required this.answerId,
    required this.originalName,
    required this.storedName,
    required this.mediaType,
    required this.sizeBytes,
    required this.description,
    required this.createdBy,
    required this.createdAt,
  });

  final int id;
  final int answerId;
  final String originalName;
  final String storedName;
  final String mediaType;
  final int sizeBytes;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  factory StoredEvidenceFile.fromRow(Row row) => StoredEvidenceFile(
    id: row['id'] as int,
    answerId: row['answer_id'] as int,
    originalName: row['original_name'] as String,
    storedName: row['stored_name'] as String,
    mediaType: row['media_type'] as String,
    sizeBytes: row['size_bytes'] as int,
    description: row['description'] as String,
    createdBy: row['created_by'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}

/// Guarda archivos en un directorio privado, fuera de build/web.
class FileEvidenceStore {
  FileEvidenceStore(this._db, String? directoryPath)
    : _directory = directoryPath == null ? null : Directory(directoryPath) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS evidence_files (
        id INTEGER PRIMARY KEY,
        answer_id INTEGER NOT NULL REFERENCES answers(id) ON DELETE CASCADE,
        original_name TEXT NOT NULL,
        stored_name TEXT NOT NULL UNIQUE,
        media_type TEXT NOT NULL,
        size_bytes INTEGER NOT NULL,
        description TEXT NOT NULL,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  final Database _db;
  final Directory? _directory;

  String? get directoryPath => _directory?.absolute.path;

  List<StoredEvidenceFile> filesForAnswer(int answerId) => _db
      .select('SELECT * FROM evidence_files WHERE answer_id = ? ORDER BY id', [
        answerId,
      ])
      .map(StoredEvidenceFile.fromRow)
      .toList(growable: false);

  StoredEvidenceFile? getFile(int id) {
    final rows = _db.select('SELECT * FROM evidence_files WHERE id = ?', [id]);
    return rows.isEmpty ? null : StoredEvidenceFile.fromRow(rows.single);
  }

  File fileFor(StoredEvidenceFile value) {
    final root = _directory;
    if (root == null ||
        !RegExp(r'^[a-f0-9]{32}\.(pdf|png|jpg|jpeg|docx|xlsx)$')
            .hasMatch(value.storedName)) {
      throw StateError('Ruta de evidencia no disponible.');
    }
    return File('${root.path}${Platform.pathSeparator}${value.storedName}');
  }

  bool hasEvidence(int answerId) =>
      (_db.select(
            'SELECT EXISTS(SELECT 1 FROM evidence_files WHERE answer_id = ?) AS found',
            [answerId],
          ).single['found']
          as int) ==
      1;

  Future<StoredEvidenceFile> addFile({
    required int evaluationId,
    required int itemId,
    required String originalName,
    required String mediaType,
    required List<int> bytes,
    required String description,
    required String createdBy,
  }) async {
    final root = _directory;
    if (root == null)
      throw StateError('Directorio de evidencia no configurado.');
    final cleanName = originalName.trim();
    final cleanDescription = description.trim();
    final cleanAuthor = createdBy.trim();
    final extension = cleanName.split('.').last.toLowerCase();
    if (cleanName.isEmpty ||
        cleanName.length > 160 ||
        cleanName.contains('/') ||
        cleanName.contains('\\') ||
        cleanName.contains('..') ||
        RegExp(r'[\x00-\x1f]').hasMatch(cleanName) ||
        evidenceMediaTypes[extension] != mediaType ||
        cleanDescription.isEmpty ||
        cleanAuthor.isEmpty ||
        bytes.isEmpty ||
        bytes.length > maxEvidenceFileBytes) {
      throw ArgumentError('Archivo, tamaño o descripción inválidos.');
    }
    await root.create(recursive: true);
    final random = Random.secure();
    final key = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final storedName = '$key.$extension';
    final temporary = File('${root.path}${Platform.pathSeparator}.$key.upload');
    final destination = File(
      '${root.path}${Platform.pathSeparator}$storedName',
    );
    await temporary.writeAsBytes(bytes, flush: true);
    late final int id;
    var committed = false;
    try {
      _db.execute('BEGIN IMMEDIATE');
      try {
        final answerId = _writableAnswerId(evaluationId, itemId);
        final now = DateTime.now().toUtc().toIso8601String();
        _db.execute(
          'INSERT INTO evidence_files (answer_id, original_name, stored_name, '
          'media_type, size_bytes, description, created_by, created_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [
            answerId,
            cleanName,
            storedName,
            mediaType,
            bytes.length,
            cleanDescription,
            cleanAuthor,
            now,
          ],
        );
        id = _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;
        _updateScore(evaluationId, now);
        temporary.renameSync(destination.path);
        _db.execute('COMMIT');
        committed = true;
      } catch (_) {
        _db.execute('ROLLBACK');
        rethrow;
      }
    } finally {
      if (temporary.existsSync()) temporary.deleteSync();
      if (!committed && destination.existsSync()) destination.deleteSync();
    }
    return getFile(id)!;
  }

  void deleteFile({
    required int evaluationId,
    required int itemId,
    required int fileId,
  }) {
    final answerId = _writableAnswerId(evaluationId, itemId);
    final value = getFile(fileId);
    if (value == null || value.answerId != answerId) {
      throw StateError('Archivo no encontrado.');
    }
    final file = fileFor(value);
    final now = DateTime.now().toUtc().toIso8601String();
    _db.execute('BEGIN IMMEDIATE');
    try {
      _db.execute('DELETE FROM evidence_files WHERE id = ?', [fileId]);
      _updateScore(evaluationId, now);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
    // Si falla el borrado físico, queda un archivo privado huérfano; la DB y
    // el resultado ya son consistentes y el archivo no tiene URL pública.
    try {
      if (file.existsSync()) file.deleteSync();
    } on FileSystemException {
      // Un procedimiento de mantenimiento puede limpiar archivos huérfanos.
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

import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'evaluation_store.dart';
import 'file_evidence_store.dart';
import 'request_security.dart';

class FileEvidenceApi {
  FileEvidenceApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/evaluations/<id>/answers/<itemId>/files', _list)
      ..post('/api/evaluations/<id>/answers/<itemId>/files', _add)
      ..delete('/api/evaluations/<id>/answers/<itemId>/files/<fileId>', _delete)
      ..get('/api/evidence-files/<fileId>/download', _download);
    return router.call;
  }

  Response _list(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final answer = _answer(id, itemId);
    if (answer == null)
      return _json(404, {'error': 'Respuesta no encontrada.'});
    return _json(200, {
      'files': store.files.filesForAnswer(answer).map(_metadata).toList(),
    });
  }

  Future<Response> _add(Request request, String id, String itemId) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final evaluationId = int.tryParse(id);
    final item = int.tryParse(itemId);
    if (evaluationId == null || item == null || _answer(id, itemId) == null) {
      return _json(404, {'error': 'Respuesta no encontrada.'});
    }
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      bytes.addAll(chunk);
      if (bytes.length > 14 * 1024 * 1024) {
        return _json(413, {'error': 'El archivo supera 10 MB.'});
      }
    }
    Map<String, dynamic> body;
    try {
      final parsed = jsonDecode(utf8.decode(bytes));
      if (parsed is! Map<String, dynamic>) throw const FormatException();
      body = parsed;
    } on FormatException {
      return _json(400, {'error': 'Solicitud JSON inválida.'});
    }
    if (body['fileName'] is! String ||
        body['mediaType'] is! String ||
        body['description'] is! String ||
        body['contentBase64'] is! String) {
      return _json(400, {'error': 'Faltan datos del archivo.'});
    }
    try {
      final content = base64Decode(body['contentBase64'] as String);
      if (content.length > maxEvidenceFileBytes) {
        return _json(413, {'error': 'El archivo supera 10 MB.'});
      }
      final result = await store.files.addFile(
        evaluationId: evaluationId,
        itemId: item,
        originalName: body['fileName'] as String,
        mediaType: body['mediaType'] as String,
        bytes: content,
        description: body['description'] as String,
        createdBy: security.session(request)!.user.displayName,
      );
      return _json(201, _metadata(result));
    } on FormatException {
      return _json(400, {'error': 'Contenido base64 inválido.'});
    } on ArgumentError {
      return _json(400, {'error': 'Archivo o descripción inválidos.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación no admite cambios.'});
    } on FileSystemException {
      return _json(503, {'error': 'No se pudo guardar el archivo.'});
    }
  }

  Response _delete(Request request, String id, String itemId, String fileId) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final evaluationId = int.tryParse(id);
    final item = int.tryParse(itemId);
    final file = int.tryParse(fileId);
    if (evaluationId == null ||
        item == null ||
        file == null ||
        _answer(id, itemId) == null) {
      return _json(404, {'error': 'Archivo no encontrado.'});
    }
    try {
      store.files.deleteFile(
        evaluationId: evaluationId,
        itemId: item,
        fileId: file,
      );
      return Response(204);
    } on StateError {
      return _json(409, {'error': 'Archivo ausente o evaluación cerrada.'});
    }
  }

  Response _download(Request request, String fileId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final id = int.tryParse(fileId);
    final value = id == null ? null : store.files.getFile(id);
    if (value == null) return _json(404, {'error': 'Archivo no encontrado.'});
    final file = store.files.fileFor(value);
    if (!file.existsSync()) {
      return _json(404, {'error': 'Archivo no disponible.'});
    }
    return Response.ok(
      file.openRead(),
      headers: {
        'content-type': 'application/octet-stream',
        'content-length': '${value.sizeBytes}',
        'content-disposition':
            "attachment; filename*=UTF-8''${Uri.encodeComponent(value.originalName)}",
        'x-content-type-options': 'nosniff',
        'cache-control': 'no-store',
      },
    );
  }

  int? _answer(String id, String itemId) {
    final evaluationId = int.tryParse(id);
    final item = int.tryParse(itemId);
    if (evaluationId == null || evaluationId < 1 || item == null || item < 1) {
      return null;
    }
    return store.answers
        .getAnswer(evaluationId: evaluationId, itemId: item)
        ?.id;
  }

  Response? _guard(Request request, {bool write = false}) {
    final session = security.session(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (write && session.user.role == UserRole.consultant) {
      return _json(403, {'error': 'Permiso insuficiente.'});
    }
    if (write && !security.validCsrf(request, session)) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    return null;
  }

  Map<String, Object?> _metadata(StoredEvidenceFile value) => {
    'id': value.id,
    'type': 'file',
    'fileName': value.originalName,
    'mediaType': value.mediaType,
    'sizeBytes': value.sizeBytes,
    'description': value.description,
    'createdBy': value.createdBy,
    'createdAt': value.createdAt.toIso8601String(),
    'downloadUrl': '/api/evidence-files/${value.id}/download',
  };

  Response _json(int status, Map<String, Object?> body) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  );
}

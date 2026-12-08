import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'auth_store.dart';
import 'content_store.dart';
import 'evaluation_store.dart';
import 'request_security.dart';

class ContentApi {
  ContentApi(EvaluationStore store)
    : content = store.content,
      security = RequestSecurity(store.auth);

  final ContentStore content;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/content/families', _families)
      ..post('/api/content/families', _createFamily)
      ..put('/api/content/families/<id>', _updateFamily)
      ..delete('/api/content/families/<id>', _deleteFamily)
      ..get('/api/content/parts', _parts)
      ..post('/api/content/parts', _createPart)
      ..put('/api/content/parts/<id>', _updatePart)
      ..delete('/api/content/parts/<id>', _deletePart)
      ..post('/api/content/parts/<id>/publish', _publish)
      ..get('/api/content/parts/<id>/sections', _sections)
      ..post('/api/content/parts/<id>/sections', _createSection)
      ..put('/api/content/sections/<id>', _updateSection)
      ..delete('/api/content/sections/<id>', _deleteSection)
      ..get('/api/content/sections/<id>/items', _items)
      ..post('/api/content/sections/<id>/items', _createItem)
      ..put('/api/content/items/<id>', _updateItem)
      ..delete('/api/content/items/<id>', _deleteItem);
    return router.call;
  }

  Response _families(Request request) =>
      _read(request, 'families', content.families);
  Response _parts(Request request) => _read(request, 'parts', content.parts);
  Response _sections(Request request, String id) =>
      _read(request, 'sections', () => content.sections(_id(id)));
  Response _items(Request request, String id) =>
      _read(request, 'items', () => content.items(_id(id)));

  Future<Response> _createFamily(Request request) =>
      _write(request, (body, actor) => content.createFamily(body, actor), 201);
  Future<Response> _updateFamily(Request request, String id) => _write(
    request,
    (body, actor) => content.updateFamily(_id(id), body, actor),
  );
  Response _deleteFamily(Request request, String id) =>
      _remove(request, (actor) => content.deleteFamily(_id(id), actor));

  Future<Response> _createPart(Request request) =>
      _write(request, (body, actor) => content.createPart(body, actor), 201);
  Future<Response> _updatePart(Request request, String id) => _write(
    request,
    (body, actor) => content.updatePart(_id(id), body, actor),
  );
  Response _deletePart(Request request, String id) =>
      _remove(request, (actor) => content.deletePart(_id(id), actor));

  Future<Response> _createSection(Request request, String id) => _write(
    request,
    (body, actor) => content.createSection(_id(id), body, actor),
    201,
  );
  Future<Response> _updateSection(Request request, String id) => _write(
    request,
    (body, actor) => content.updateSection(_id(id), body, actor),
  );
  Response _deleteSection(Request request, String id) =>
      _remove(request, (actor) => content.deleteSection(_id(id), actor));

  Future<Response> _createItem(Request request, String id) => _write(
    request,
    (body, actor) => content.createItem(_id(id), body, actor),
    201,
  );
  Future<Response> _updateItem(Request request, String id) => _write(
    request,
    (body, actor) => content.updateItem(_id(id), body, actor),
  );
  Response _deleteItem(Request request, String id) =>
      _remove(request, (actor) => content.deleteItem(_id(id), actor));

  Response _publish(Request request, String id) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    try {
      final versionId = content.publishChecklist(
        _id(id),
        security.session(request)!.user.displayName,
      );
      return _json(201, {'checklistVersionId': versionId});
    } on ArgumentError {
      return _json(400, {'error': 'Identificador inválido.'});
    } on StateError catch (failure) {
      return _json(409, {'error': failure.message});
    } on SqliteException {
      return _json(409, {'error': 'La lista no pudo publicarse.'});
    }
  }

  Response _read(
    Request request,
    String key,
    List<Map<String, Object?>> Function() load,
  ) {
    final denied = _guard(request);
    if (denied != null) return denied;
    try {
      return _json(200, {key: load()});
    } on ArgumentError {
      return _json(400, {'error': 'Identificador inválido.'});
    }
  }

  Future<Response> _write(
    Request request,
    Map<String, Object?> Function(Map<String, dynamic>, String) save, [
    int status = 200,
  ]) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    Map<String, dynamic> body;
    try {
      final parsed = jsonDecode(await request.readAsString());
      if (parsed is! Map<String, dynamic>) throw const FormatException();
      body = parsed;
    } on FormatException {
      return _json(400, {'error': 'Solicitud JSON inválida.'});
    }
    try {
      return _json(
        status,
        save(body, security.session(request)!.user.displayName),
      );
    } on ArgumentError catch (failure) {
      return _json(400, {'error': failure.message});
    } on StateError catch (failure) {
      return _json(409, {'error': failure.message});
    } on SqliteException {
      return _json(409, {'error': 'Código repetido o contenido en uso.'});
    }
  }

  Response _remove(Request request, void Function(String) remove) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    try {
      remove(security.session(request)!.user.displayName);
      return Response(204);
    } on ArgumentError {
      return _json(400, {'error': 'Identificador inválido.'});
    } on StateError catch (failure) {
      return _json(409, {'error': failure.message});
    } on SqliteException {
      return _json(409, {'error': 'Contenido en uso; desactívalo.'});
    }
  }

  Response? _guard(Request request, {bool write = false}) {
    final session = security.session(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (write && session.user.role != UserRole.administrator) {
      return _json(403, {'error': 'Permiso de administrador requerido.'});
    }
    if (write && !security.validCsrf(request, session)) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    return null;
  }

  int _id(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null || parsed < 1) throw ArgumentError('ID inválido.');
    return parsed;
  }

  Response _json(int status, Map<String, Object?> body) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  );
}

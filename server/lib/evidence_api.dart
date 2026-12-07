import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'evidence_store.dart';
import 'evaluation_store.dart';
import 'request_security.dart';

class EvidenceApi {
  EvidenceApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/evaluations/<id>/answers/<itemId>/evidences', _list)
      ..post('/api/evaluations/<id>/answers/<itemId>/evidences', _add)
      ..delete(
        '/api/evaluations/<id>/answers/<itemId>/evidences/<evidenceId>',
        _delete,
      );
    return router.call;
  }

  Response _list(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _answerIds(id, itemId);
    if (ids == null) return _json(404, {'error': 'Respuesta no encontrada.'});
    final answer = store.answers.getAnswer(
      evaluationId: ids.$1,
      itemId: ids.$2,
    );
    if (answer == null)
      return _json(404, {'error': 'Respuesta no encontrada.'});
    return _json(200, {
      'evidences': store.evidences
          .linksForAnswer(answer.id)
          .map(_jsonLink)
          .toList(),
    });
  }

  Future<Response> _add(Request request, String id, String itemId) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _answerIds(id, itemId);
    if (ids == null) return _json(404, {'error': 'Respuesta no encontrada.'});
    final answer = store.answers.getAnswer(
      evaluationId: ids.$1,
      itemId: ids.$2,
    );
    if (answer == null)
      return _json(404, {'error': 'Respuesta no encontrada.'});
    final body = await _readObject(request);
    if (body == null ||
        body['url'] is! String ||
        body['description'] is! String) {
      return _json(400, {'error': 'Enlace y descripción obligatorios.'});
    }
    try {
      final evidence = store.evidences.addLink(
        evaluationId: ids.$1,
        itemId: ids.$2,
        url: body['url'] as String,
        description: body['description'] as String,
        createdBy: security.session(request)!.user.displayName,
      );
      return _json(201, _jsonLink(evidence));
    } on ArgumentError {
      return _json(400, {'error': 'Enlace o descripción inválidos.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación no admite cambios.'});
    }
  }

  Response _delete(
    Request request,
    String id,
    String itemId,
    String evidenceId,
  ) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _answerIds(id, itemId);
    final parsedEvidence = int.tryParse(evidenceId);
    if (ids == null || parsedEvidence == null || parsedEvidence < 1) {
      return _json(404, {'error': 'Evidencia no encontrada.'});
    }
    try {
      store.evidences.deleteLink(
        evaluationId: ids.$1,
        itemId: ids.$2,
        evidenceId: parsedEvidence,
      );
      return Response(204);
    } on StateError {
      return _json(409, {'error': 'Evidencia ausente o evaluación cerrada.'});
    }
  }

  (int, int)? _answerIds(String id, String itemId) {
    final evaluation = int.tryParse(id);
    final item = int.tryParse(itemId);
    return evaluation == null || evaluation < 1 || item == null || item < 1
        ? null
        : (evaluation, item);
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

  Future<Map<String, dynamic>?> _readObject(Request request) async {
    try {
      final value = jsonDecode(await request.readAsString());
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  Map<String, Object?> _jsonLink(EvidenceLink value) => {
    'id': value.id,
    'type': 'link',
    'url': value.url,
    'description': value.description,
    'createdBy': value.createdBy,
    'createdAt': value.createdAt.toIso8601String(),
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

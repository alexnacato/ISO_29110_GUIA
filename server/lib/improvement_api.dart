import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'evaluation_store.dart';
import 'improvement_store.dart';
import 'request_security.dart';

class ImprovementApi {
  ImprovementApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/evaluations/<id>/improvements', _list)
      ..put('/api/evaluations/<id>/improvements/<itemId>', _save);
    return router.call;
  }

  Response _list(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final evaluationId = int.tryParse(id);
    if (evaluationId == null || store.getEvaluation(evaluationId) == null) {
      return _json(404, {'error': 'Evaluación no encontrada.'});
    }
    return _json(200, {
      'gaps': store.improvements
          .gapsForEvaluation(evaluationId)
          .map(_gapJson)
          .toList(growable: false),
    });
  }

  Future<Response> _save(Request request, String id, String itemId) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final evaluationId = int.tryParse(id);
    final parsedItem = int.tryParse(itemId);
    if (evaluationId == null ||
        parsedItem == null ||
        store.getEvaluation(evaluationId) == null) {
      return _json(404, {'error': 'Evaluación o ítem no encontrado.'});
    }
    final body = await _readObject(request);
    if (body == null ||
        body['description'] is! String ||
        body['owner'] is! String ||
        body['dueAt'] is! String) {
      return _json(400, {'error': 'Datos de acción inválidos.'});
    }
    try {
      final saved = store.improvements.saveAction(
        evaluationId: evaluationId,
        itemId: parsedItem,
        description: body['description'] as String,
        owner: body['owner'] as String,
        dueAt: body['dueAt'] as String,
        updatedBy: security.session(request)!.user.displayName,
      );
      return _json(200, _gapJson(saved));
    } on ArgumentError {
      return _json(400, {'error': 'Datos de acción inválidos.'});
    } on StateError {
      return _json(409, {'error': 'El ítem no tiene una brecha P/NC.'});
    }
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

  Map<String, Object?> _gapJson(ImprovementGap gap) => {
    'itemId': gap.itemId,
    'code': gap.code,
    'process': gap.process,
    'question': gap.question,
    'expectedEvidence': gap.expectedEvidence,
    'value': gap.value,
    'observation': gap.observation,
    'responsible': gap.responsible,
    'action': gap.action == null
        ? null
        : {
            'description': gap.action!.description,
            'owner': gap.action!.owner,
            'dueAt': gap.action!.dueAt,
            'updatedBy': gap.action!.updatedBy,
            'updatedAt': gap.action!.updatedAt.toIso8601String(),
          },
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

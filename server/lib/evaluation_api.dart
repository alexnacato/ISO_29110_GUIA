import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'evaluation_store.dart';
import 'request_security.dart';

/// Acceso HTTP a organizaciones y evaluaciones, con permisos en el servidor.
class EvaluationApi {
  EvaluationApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/organizations', _listOrganizations)
      ..post('/api/organizations', _createOrganization)
      ..get('/api/checklists/reviewed', _reviewedChecklists)
      ..get('/api/organizations/<id>', _getOrganization)
      ..post('/api/organizations/<id>/evaluations', _createEvaluation)
      ..get('/api/organizations/<id>/evaluations', _listEvaluations)
      ..get('/api/evaluations/<id>', _getEvaluation)
      ..post('/api/evaluations/<id>/finalize', _finalizeEvaluation);
    return router.call;
  }

  Response _listOrganizations(Request request) {
    final denied = _guard(request);
    if (denied != null) return denied;
    return _json(200, {
      'organizations': store
          .listOrganizations()
          .map(_organizationJson)
          .toList(),
    });
  }

  Response _reviewedChecklists(Request request) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final preferredIds = store
        .currentChecklists()
        .map((list) => list.id)
        .toSet();
    return _json(200, {
      'checklists': store
          .evaluationChoices()
          .map(
            (value) => {
              'id': value.id,
              'partCode': value.partCode,
              'version': value.version,
              'reviewedAt': value.reviewedAt?.toIso8601String(),
              'itemCount': value.itemCount,
              'preferred': preferredIds.contains(value.id),
            },
          )
          .toList(),
    });
  }

  Future<Response> _createOrganization(Request request) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final body = await _readObject(request);
    if (body == null) return _json(400, {'error': 'Solicitud JSON no válida.'});
    final name = body['name'];
    final peopleCount = body['peopleCount'];
    final targetProfile = body['targetProfile'];
    if (name is! String || peopleCount is! int || targetProfile is! String) {
      return _json(400, {'error': 'Datos de organización inválidos.'});
    }
    try {
      final organization = store.createOrganization(
        name: name,
        peopleCount: peopleCount,
        targetProfile: targetProfile,
      );
      return _json(201, _organizationJson(organization));
    } on ArgumentError {
      return _json(400, {'error': 'Datos de organización inválidos.'});
    }
  }

  Response _getOrganization(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1)
      return _json(400, {'error': 'ID inválido.'});
    final organization = store.getOrganization(parsed);
    return organization == null
        ? _json(404, {'error': 'Organización no encontrada.'})
        : _json(200, _organizationJson(organization));
  }

  Future<Response> _createEvaluation(Request request, String id) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final organizationId = int.tryParse(id);
    if (organizationId == null || organizationId < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    final body = await _readObject(request);
    if (body == null || body['checklistVersionId'] is! int) {
      return _json(400, {'error': 'Versión de lista inválida.'});
    }
    final selectedVersionId = body['checklistVersionId'] as int;
    if (!store.evaluationChoices().any(
      (list) => list.id == selectedVersionId,
    )) {
      return _json(422, {'error': 'Elige una versión disponible de la lista.'});
    }
    final actor = security.session(request)!.user;
    try {
      final evaluation = store.createEvaluation(
        organizationId: organizationId,
        checklistVersionId: selectedVersionId,
        evaluator: actor.displayName,
      );
      return _json(201, _evaluationJson(evaluation));
    } on ArgumentError {
      return _json(404, {'error': 'Organización no encontrada.'});
    } on StateError {
      return _json(422, {'error': 'La lista debe estar revisada.'});
    }
  }

  Response _listEvaluations(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final organizationId = int.tryParse(id);
    if (organizationId == null || organizationId < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    if (store.getOrganization(organizationId) == null) {
      return _json(404, {'error': 'Organización no encontrada.'});
    }
    return _json(200, {
      'evaluations': store
          .evaluationsForOrganization(organizationId)
          .map(_evaluationJson)
          .toList(),
    });
  }

  Response _getEvaluation(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1)
      return _json(400, {'error': 'ID inválido.'});
    final evaluation = store.getEvaluation(parsed);
    return evaluation == null
        ? _json(404, {'error': 'Evaluación no encontrada.'})
        : _json(200, _evaluationJson(evaluation));
  }

  Response _finalizeEvaluation(Request request, String id) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    try {
      return _json(200, _evaluationJson(store.finalizeEvaluation(parsed)));
    } on ArgumentError {
      return _json(404, {'error': 'Evaluación no encontrada.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación ya está finalizada.'});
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

  Map<String, Object> _organizationJson(Organization value) => {
    'id': value.id,
    'name': value.name,
    'peopleCount': value.peopleCount,
    'targetProfile': value.targetProfile,
    'createdAt': value.createdAt.toIso8601String(),
  };

  Map<String, Object> _evaluationJson(Evaluation value) => {
    'id': value.id,
    'organizationId': value.organizationId,
    'checklistVersionId': value.checklistVersionId,
    'partCode': value.partCode,
    'listVersion': value.listVersion,
    'evaluator': value.evaluator,
    'status': value.status,
    if (value.scorePercent != null) 'scorePercent': value.scorePercent!,
    if (value.applicationState != null)
      'applicationState': value.applicationState!,
    if (value.finalizedAt != null)
      'finalizedAt': value.finalizedAt!.toIso8601String(),
    'createdAt': value.createdAt.toIso8601String(),
    'updatedAt': value.updatedAt.toIso8601String(),
  };

  Response _json(int status, Map<String, Object> body) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  );
}

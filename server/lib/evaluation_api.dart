import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'evaluation_store.dart';
import 'project_team.dart';
import 'request_security.dart';

/// Acceso HTTP a organizaciones y evaluaciones, con permisos en el servidor.
class EvaluationApi {
  EvaluationApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/library/checklists/<code>', _publicChecklist)
      ..get('/api/organizations', _listOrganizations)
      ..post('/api/organizations', _createOrganization)
      ..get('/api/checklists/reviewed', _reviewedChecklists)
      ..get('/api/organizations/<id>', _getOrganization)
      ..get('/api/organizations/<id>/team', _team)
      ..put('/api/organizations/<id>/team/<userId>', _setTeamRoles)
      ..post('/api/organizations/<id>/evaluations', _createEvaluation)
      ..get('/api/organizations/<id>/evaluations', _listEvaluations)
      ..get('/api/evaluations/<id>', _getEvaluation)
      ..post('/api/evaluations/<id>/finalize', _finalizeEvaluation);
    return router.call;
  }

  Response _publicChecklist(Request request, String code) {
    final list = store
        .currentChecklists()
        .where((value) => value.partCode == code)
        .firstOrNull;
    if (list == null)
      return _json(404, {'error': 'No hay una lista activa para esta norma.'});
    final sections = <String, int>{};
    for (final item in store.answers.itemsForVersion(list.id)) {
      sections.update(item.process, (count) => count + 1, ifAbsent: () => 1);
    }
    return _json(200, {
      'version': list.version,
      'reviewed': list.reviewedAt != null,
      'itemCount': list.itemCount,
      'sections': sections,
    });
  }

  Response _listOrganizations(Request request) {
    final denied = _guard(request);
    if (denied != null) return denied;
    return _json(200, {
      'organizations': store
          .listOrganizations()
          .where(
            (org) => store.teams
                .access(security.session(request)!.user, org.id)
                .canRead,
          )
          .map(_organizationJson)
          .toList(),
    });
  }

  Response _team(Request request, String id) {
    final denied = _teamGuard(request);
    if (denied != null) return denied;
    final org = int.tryParse(id);
    if (org == null || store.getOrganization(org) == null) {
      return _json(404, {'error': 'Organización no encontrada.'});
    }
    return _json(200, {
      'managed': store.teams.isManaged(org),
      'assignments': {
        for (final entry in store.teams.assignments(org).entries)
          '${entry.key}': entry.value.map((role) => role.name).toList(),
      },
    });
  }

  Future<Response> _setTeamRoles(
    Request request,
    String id,
    String userId,
  ) async {
    final denied = _teamGuard(request, write: true);
    if (denied != null) return denied;
    final org = int.tryParse(id);
    final memberId = int.tryParse(userId);
    if (org == null || store.getOrganization(org) == null || memberId == null) {
      return _json(404, {'error': 'Organización o cuenta no encontrada.'});
    }
    final body = await _readObject(request);
    final recheck = _teamGuard(request, write: true);
    if (recheck != null) return recheck;
    final member = store.auth.getUser(memberId);
    if (member == null) return _json(404, {'error': 'Cuenta no encontrada.'});
    final codes = body?['roles'];
    if (codes is! List ||
        codes.length > ProjectRole.values.length ||
        codes.any(
          (code) => !ProjectRole.values.any((role) => role.name == code),
        )) {
      return _json(400, {'error': 'Roles del Perfil Básico inválidos.'});
    }
    final roles = codes
        .map((code) => ProjectRole.values.byName(code as String))
        .toSet();
    if (roles.isNotEmpty &&
        (!member.active ||
            (member.role == UserRole.consultant &&
                !roles.every((role) => role == ProjectRole.CL)) ||
            (member.role != UserRole.consultant &&
                roles.contains(ProjectRole.CL)))) {
      return _json(400, {
        'error': 'Asigna CL a una cuenta consultora activa y los demás roles a cuentas activas del equipo.',
      });
    }
    store.teams.setRoles(org, memberId, roles);
    return _team(request, id);
  }

  Response? _teamGuard(Request request, {bool write = false}) {
    final denied = _guard(request, write: write);
    if (denied != null) return denied;
    return security.session(request)!.user.role == UserRole.administrator
        ? null
        : _json(403, {'error': 'Permiso de administrador requerido.'});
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
    final choice = store
        .evaluationChoices()
        .where((list) => list.id == selectedVersionId)
        .firstOrNull;
    if (choice == null) {
      return _json(422, {'error': 'Elige una versión disponible de la lista.'});
    }
    final recheck = _guard(request, write: true);
    if (recheck != null) return recheck;
    final actor = security.session(request)!.user;
    final access = store.teams.access(actor, organizationId);
    if (!access.canWrite) {
      return _json(403, {
        'error': 'Se requiere un rol de equipo en esta organización.',
      });
    }
    if (access.managed && choice.partCode == basicProfileCode) {
      final draft = store
          .evaluationsForOrganization(organizationId)
          .where(
            (value) =>
                value.partCode == basicProfileCode &&
                value.status == 'in_progress',
          )
          .firstOrNull;
      if (draft != null) return _json(200, _evaluationJson(request, draft));
    }
    try {
      final evaluation = store.createEvaluation(
        organizationId: organizationId,
        checklistVersionId: selectedVersionId,
        evaluator: actor.displayName,
      );
      return _json(201, _evaluationJson(request, evaluation));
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
    final access = store.teams.access(
      security.session(request)!.user,
      organizationId,
    );
    return _json(200, {
      'evaluations': store
          .evaluationsForOrganization(organizationId)
          .where(
            (value) => !access.publishedOnly || value.status == 'finalized',
          )
          .map((evaluation) => _evaluationJson(request, evaluation))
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
        : _json(200, _evaluationJson(request, evaluation));
  }

  Response _finalizeEvaluation(Request request, String id) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    final evaluation = store.getEvaluation(parsed);
    if (evaluation == null)
      return _json(404, {'error': 'Evaluación no encontrada.'});
    final access = store.teams.access(
      security.session(request)!.user,
      evaluation.organizationId,
    );
    if (!access.canFinalize(evaluation.partCode)) {
      return _json(403, {
        'error':
            'Solo GP, LT o un administrador pueden finalizar el Perfil Básico.',
      });
    }
    try {
      return _json(
        200,
        _evaluationJson(request, store.finalizeEvaluation(parsed)),
      );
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
    'managedTeam': store.teams.isManaged(value.id),
    'createdAt': value.createdAt.toIso8601String(),
  };

  Map<String, Object> _evaluationJson(Request request, Evaluation value) => {
    'id': value.id,
    'organizationId': value.organizationId,
    'checklistVersionId': value.checklistVersionId,
    'partCode': value.partCode,
    'listVersion': value.listVersion,
    'evaluator': value.evaluator,
    'status': value.status,
    'canFinalize': store.teams
        .access(security.session(request)!.user, value.organizationId)
        .canFinalize(value.partCode),
    'canExport': !store.teams
        .access(security.session(request)!.user, value.organizationId)
        .scopesDraft(value.partCode, value.status),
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

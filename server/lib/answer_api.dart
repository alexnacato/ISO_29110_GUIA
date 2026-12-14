import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'answer_store.dart';
import 'auth_store.dart';
import 'evaluation_store.dart';
import 'official_sources.dart';
import 'project_team.dart';
import 'request_security.dart';

/// Ítems y respuestas de una evaluación revisada.
class AnswerApi {
  AnswerApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/evaluations/<id>/items', _items)
      ..get('/api/evaluations/<id>/answers', _answers)
      ..get('/api/evaluations/<id>/answers/<itemId>', _answer)
      ..put('/api/evaluations/<id>/answers/<itemId>', _saveAnswer)
      ..get('/api/evaluations/<id>/answers/<itemId>/attachments', _attachments)
      ..post('/api/evaluations/<id>/answers/<itemId>/attachments', _upload)
      ..get(
        '/api/evaluations/<id>/answers/<itemId>/attachments/<fileId>',
        _download,
      )
      ..delete(
        '/api/evaluations/<id>/answers/<itemId>/attachments/<fileId>',
        _deleteAttachment,
      )
      ..get('/api/evaluations/<id>/answers/<itemId>/links', _links)
      ..post('/api/evaluations/<id>/answers/<itemId>/links', _addLink)
      ..delete(
        '/api/evaluations/<id>/answers/<itemId>/links/<linkId>',
        _deleteLink,
      )
      ..get('/api/evaluations/<id>/answers/<itemId>/history', _history);
    return router.call;
  }

  Response _links(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null ||
        store.answers.getAnswer(evaluationId: ids.$1, itemId: ids.$2) == null)
      return _json(404, {'error': 'Respuesta no encontrada.'});
    return _json(200, {
      'links': store.answers.evidenceLinksFor(ids.$1, ids.$2),
    });
  }

  Future<Response> _addLink(Request request, String id, String itemId) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    const maxLinkBody = 16 * 1024;
    if ((request.contentLength ?? 0) > maxLinkBody) {
      return _json(413, {'error': 'Datos de enlace demasiado extensos.'});
    }
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      if (bytes.length + chunk.length > maxLinkBody) {
        return _json(413, {'error': 'Datos de enlace demasiado extensos.'});
      }
      bytes.addAll(chunk);
    }
    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, dynamic>) body = decoded;
    } on FormatException {
      return _json(400, {'error': 'Solicitud JSON inválida.'});
    }
    final url = body?['url'];
    final description = body?['description'];
    if (ids == null ||
        url is! String ||
        url.length > 2048 ||
        description is! String ||
        description.trim().isEmpty ||
        description.length > 500)
      return _json(400, {
        'error': 'Escribe un enlace y una descripción válidos.',
      });
    final parsed = Uri.tryParse(url.trim());
    if (parsed == null ||
        !const {'http', 'https'}.contains(parsed.scheme) ||
        parsed.host.isEmpty)
      return _json(400, {'error': 'El enlace debe ser HTTP o HTTPS.'});
    try {
      final denied = _itemWriteGuard(request, ids);
      if (denied != null) return denied;
      final linkId = store.answers.addEvidenceLink(
        ids.$1,
        ids.$2,
        url.trim(),
        description.trim(),
        security.session(request)!.user.displayName,
      );
      return _json(201, {'id': linkId});
    } on ArgumentError {
      return _json(404, {'error': 'Guarda primero la respuesta.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación está finalizada.'});
    }
  }

  Response _deleteLink(
    Request request,
    String id,
    String itemId,
    String linkId,
  ) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    final parsed = int.tryParse(linkId);
    if (ids == null || parsed == null || parsed < 1)
      return _json(400, {'error': 'ID inválido.'});
    try {
      final denied = _itemWriteGuard(request, ids);
      if (denied != null) return denied;
      return store.answers.deleteEvidenceLink(ids.$1, ids.$2, parsed)
          ? _json(200, {'ok': true})
          : _json(404, {'error': 'Enlace no encontrado.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación está finalizada.'});
    }
  }

  Response _attachments(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null ||
        store.answers.getAnswer(evaluationId: ids.$1, itemId: ids.$2) == null) {
      return _json(404, {'error': 'Respuesta no encontrada.'});
    }
    return _json(200, {
      'attachments': store.answers.attachmentsFor(ids.$1, ids.$2),
    });
  }

  Future<Response> _upload(Request request, String id, String itemId) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null) return _json(400, {'error': 'ID inválido.'});
    const maximum = 10 * 1024 * 1024;
    const maxBody = 14 * 1024 * 1024;
    if ((request.contentLength ?? 0) > maxBody)
      return _json(413, {'error': 'Archivo demasiado grande.'});
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      if (bytes.length + chunk.length > maxBody)
        return _json(413, {'error': 'Archivo demasiado grande.'});
      bytes.addAll(chunk);
    }
    try {
      final body = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final filename = body['filename'];
      final encoded = body['contentBase64'];
      final description = body['description'];
      if (filename is! String ||
          encoded is! String ||
          description is! String ||
          description.trim().isEmpty ||
          description.length > 500 ||
          !RegExp(
            r'^[\p{L}\p{N} _.-]{1,120}\.(pdf|png|jpg|jpeg|xlsx|docx)$',
            unicode: true,
            caseSensitive: false,
          ).hasMatch(filename) ||
          filename.contains('..')) {
        return _json(400, {'error': 'Nombre o tipo de archivo no permitido.'});
      }
      final content = base64Decode(encoded);
      if (content.isEmpty || content.length > maximum)
        return _json(413, {'error': 'Archivo vacío o demasiado grande.'});
      final denied = _itemWriteGuard(request, ids);
      if (denied != null) return denied;
      final fileId = store.answers.addAttachment(
        evaluationId: ids.$1,
        itemId: ids.$2,
        filename: filename,
        content: content,
        createdBy: security.session(request)!.user.displayName,
        description: description,
      );
      return _json(201, {'id': fileId, 'filename': filename});
    } on FormatException {
      return _json(400, {'error': 'Contenido de archivo inválido.'});
    } on TypeError {
      return _json(400, {'error': 'Datos de archivo inválidos.'});
    } on ArgumentError {
      return _json(404, {'error': 'Guarde primero la respuesta.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación está finalizada.'});
    }
  }

  Response _deleteAttachment(
    Request request,
    String id,
    String itemId,
    String fileId,
  ) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    final file = int.tryParse(fileId);
    if (ids == null || file == null || file < 1)
      return _json(400, {'error': 'ID inválido.'});
    try {
      final denied = _itemWriteGuard(request, ids);
      if (denied != null) return denied;
      return store.answers.deleteAttachment(ids.$1, ids.$2, file)
          ? _json(200, {'ok': true})
          : _json(404, {'error': 'Archivo no encontrado.'});
    } on StateError {
      return _json(409, {'error': 'La evaluación está finalizada.'});
    }
  }

  Response _download(Request request, String id, String itemId, String fileId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    final parsedFile = int.tryParse(fileId);
    if (ids == null || parsedFile == null || parsedFile < 1)
      return _json(400, {'error': 'ID inválido.'});
    final content = store.answers.attachmentContent(ids.$1, ids.$2, parsedFile);
    if (content == null) return _json(404, {'error': 'Archivo no encontrado.'});
    final metadata = store.answers
        .attachmentsFor(ids.$1, ids.$2)
        .firstWhere((file) => file['id'] == parsedFile);
    final originalName = metadata['filename'] as String;
    final extension = originalName
        .substring(originalName.lastIndexOf('.'))
        .toLowerCase();
    return Response.ok(
      content,
      headers: {
        'content-type': 'application/octet-stream',
        'content-disposition':
            'attachment; filename="evidencia-$parsedFile$extension"',
        'x-content-type-options': 'nosniff',
        'cache-control': 'no-store',
      },
    );
  }

  Response _answers(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final evaluation = _evaluation(id);
    if (evaluation == null) {
      return _json(404, {'error': 'Evaluación no encontrada.'});
    }
    final access = store.teams.access(
      security.session(request)!.user,
      evaluation.organizationId,
    );
    final scopedItems =
        access.scopesDraft(evaluation.partCode, evaluation.status)
        ? store.answers
              .itemsForVersion(evaluation.checklistVersionId)
              .where(
                (item) =>
                    access.canAnswer(evaluation.partCode, item.responsibleRole),
              )
              .map((item) => item.id)
              .toSet()
        : null;
    return _json(200, {
      'answers': store.answers
          .answersForEvaluation(evaluation.id)
          .where(
            (answer) =>
                scopedItems == null || scopedItems.contains(answer.itemId),
          )
          .map(_answerJson)
          .toList(),
    });
  }

  Response _items(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final evaluation = _evaluation(id);
    if (evaluation == null) {
      return _json(404, {'error': 'Evaluación no encontrada.'});
    }
    final access = store.teams.access(
      security.session(request)!.user,
      evaluation.organizationId,
    );
    return _json(200, {
      'items': store.answers
          .itemsForVersion(evaluation.checklistVersionId)
          .where(
            (item) =>
                !access.scopesDraft(evaluation.partCode, evaluation.status) ||
                access.canAnswer(evaluation.partCode, item.responsibleRole),
          )
          .map((item) => _itemJson(item, evaluation, access))
          .toList(),
    });
  }

  Response _answer(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null || store.getEvaluation(ids.$1) == null) {
      return _json(404, {'error': 'Evaluación o ítem no encontrado.'});
    }
    final answer = store.answers.getAnswer(
      evaluationId: ids.$1,
      itemId: ids.$2,
    );
    return answer == null
        ? _json(404, {'error': 'Respuesta no encontrada.'})
        : _json(200, _answerJson(answer));
  }

  Future<Response> _saveAnswer(
    Request request,
    String id,
    String itemId,
  ) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null || store.getEvaluation(ids.$1) == null) {
      return _json(404, {'error': 'Evaluación o ítem no encontrado.'});
    }
    final body = await _readObject(request);
    if (body == null ||
        body['value'] is! String ||
        body['responsible'] is! String ||
        body['observedAt'] is! String ||
        body['observation'] is! String ||
        (body['evidenceUrl'] != null && body['evidenceUrl'] is! String) ||
        (body['improvementAction'] != null &&
            body['improvementAction'] is! String) ||
        (body['contributorRole'] != null &&
            body['contributorRole'] is! String) ||
        (body['naReason'] != null && body['naReason'] is! String)) {
      return _json(400, {'error': 'Datos de respuesta inválidos.'});
    }
    final valueName = (body['value'] as String).toLowerCase();
    final value = AnswerValue.values
        .where((v) => v.name == valueName)
        .firstOrNull;
    final observedAt = DateTime.tryParse(body['observedAt'] as String);
    if (value == null || observedAt == null) {
      return _json(400, {'error': 'Valor o fecha inválida.'});
    }
    try {
      final denied = _itemWriteGuard(request, ids);
      if (denied != null) return denied;
      final evaluation = store.getEvaluation(ids.$1)!;
      final actor = security.session(request)!.user;
      final access = store.teams.access(actor, evaluation.organizationId);
      final item = store.answers
          .itemsForVersion(evaluation.checklistVersionId)
          .where((item) => item.id == ids.$2)
          .firstOrNull;
      final roles = evaluation.partCode == basicProfileCode && item != null
          ? access.contributorRoles(item.responsibleRole)
          : const <ProjectRole>[];
      final requestedRole = body['contributorRole'] as String?;
      if (evaluation.partCode == basicProfileCode &&
          item != null &&
          (requestedRole == null || requestedRole.trim().isEmpty)) {
        return _json(400, {
          'error':
              'Selecciona el rol del Perfil Básico que aporta esta respuesta.',
        });
      }
      if (requestedRole != null &&
          !roles.any((role) => role.name == requestedRole)) {
        return _json(403, {
          'error': 'No se puede aportar con ese rol en esta pregunta.',
        });
      }
      final answer = store.answers.saveAnswer(
        evaluationId: ids.$1,
        itemId: ids.$2,
        value: value,
        responsible: body['responsible'] as String,
        observedAt: observedAt,
        observation: body['observation'] as String,
        evidenceUrl: body['evidenceUrl'] as String?,
        naReason: body['naReason'] as String?,
        improvementAction: body['improvementAction'] as String? ?? '',
        changedBy: actor.displayName,
        contributorRole: requestedRole,
      );
      return _json(200, _answerJson(answer));
    } on ArgumentError catch (error) {
      return _json(400, {
        'error': error.message?.toString() ?? 'Datos de respuesta inválidos.',
      });
    } on StateError {
      return _json(409, {'error': 'Ítem ajeno o evaluación cerrada.'});
    }
  }

  Response _history(Request request, String id, String itemId) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final ids = _ids(id, itemId);
    if (ids == null || store.getEvaluation(ids.$1) == null) {
      return _json(404, {'error': 'Evaluación o ítem no encontrado.'});
    }
    final answer = store.answers.getAnswer(
      evaluationId: ids.$1,
      itemId: ids.$2,
    );
    if (answer == null) {
      return _json(404, {'error': 'Respuesta no encontrada.'});
    }
    return _json(200, {
      'history': store.answers.historyFor(answer.id).map(_eventJson).toList(),
    });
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

  Evaluation? _evaluation(String id) {
    final value = int.tryParse(id);
    return value == null || value < 1 ? null : store.getEvaluation(value);
  }

  (int, int)? _ids(String id, String itemId) {
    final evaluation = int.tryParse(id);
    final item = int.tryParse(itemId);
    return evaluation == null || evaluation < 1 || item == null || item < 1
        ? null
        : (evaluation, item);
  }

  Future<Map<String, dynamic>?> _readObject(Request request) async {
    try {
      final value = jsonDecode(await request.readAsString());
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  Response? _itemWriteGuard(Request request, (int, int) ids) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final evaluation = store.getEvaluation(ids.$1);
    if (evaluation == null)
      return _json(404, {'error': 'Evaluación no encontrada.'});
    final access = store.teams.access(
      security.session(request)!.user,
      evaluation.organizationId,
    );
    if (!access.canWrite)
      return _json(403, {'error': 'Se requiere un rol del equipo.'});
    if (evaluation.partCode != basicProfileCode) return null;
    final item = store.answers
        .itemsForVersion(evaluation.checklistVersionId)
        .where((item) => item.id == ids.$2)
        .firstOrNull;
    if (item == null) return _json(404, {'error': 'Ítem no encontrado.'});
    return access.canAnswer(evaluation.partCode, item.responsibleRole)
        ? null
        : _json(403, {
            'error': 'Este ítem corresponde a otro rol del Perfil Básico.',
          });
  }

  Map<String, Object> _itemJson(
    ChecklistItem item,
    Evaluation evaluation,
    ProjectAccess access,
  ) => {
    'id': item.id,
    'code': item.code,
    'process': item.process,
    'question': item.question,
    'expectedEvidence': item.expectedEvidence,
    'criteria': item.criteria.map(
      (value, text) => MapEntry(value.name.toUpperCase(), text),
    ),
    'responsibleRole': item.responsibleRole,
    if (evaluation.partCode == basicProfileCode)
      'projectRoles': ProjectRole.parseResponsibility(item.responsibleRole)
          .map((role) => role.name)
          .toList(),
    'canEdit': access.canAnswer(evaluation.partCode, item.responsibleRole),
    if (evaluation.partCode == basicProfileCode)
      'contributorRoles': access
          .contributorRoles(item.responsibleRole)
          .map((role) => role.name)
          .toList(),
    'source': item.source,
    if ((item.sourceUrl ?? officialSources[evaluation.partCode])
        case final sourceUrl?)
      'sourceUrl': sourceUrl,
  };

  Map<String, Object?> _answerJson(Answer value) => {
    'id': value.id,
    'evaluationId': value.evaluationId,
    'itemId': value.itemId,
    'value': value.value.name.toUpperCase(),
    'responsible': value.responsible,
    if (value.contributorRole != null) 'contributorRole': value.contributorRole,
    'observedAt': value.observedAt.toIso8601String(),
    'observation': value.observation,
    'evidenceUrl': value.evidenceUrl,
    'naReason': value.naReason,
    'improvementAction': value.improvementAction,
    'updatedAt': value.updatedAt.toIso8601String(),
  };

  Map<String, Object?> _eventJson(AnswerEvent value) => {
    'id': value.id,
    'value': value.value.name.toUpperCase(),
    'responsible': value.responsible,
    'observedAt': value.observedAt.toIso8601String(),
    'observation': value.observation,
    'evidenceUrl': value.evidenceUrl,
    'naReason': value.naReason,
    'improvementAction': value.improvementAction,
    'changedBy': value.changedBy,
    if (value.contributorRole != null) 'contributorRole': value.contributorRole,
    'changedAt': value.changedAt.toIso8601String(),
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

import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'answer_store.dart';
import 'evaluation_store.dart';
import 'project_team.dart';
import 'request_security.dart';

/// Administración del catálogo mediante versiones inmutables y preliminares.
class CatalogAdminApi {
  CatalogAdminApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/admin/catalog', _list)
      ..post('/api/admin/catalog', _createVersion)
      ..post('/api/admin/catalog/<id>/activate', _activate);
    return router.call;
  }

  Response _list(Request request) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final active = store.currentChecklists().map((list) => list.id).toSet();
    return _json(200, {
      'versions': [
        for (final row in store.catalogForAdministration())
          {...row, 'active': active.contains(row['id'])},
      ],
    });
  }

  Response _activate(Request request, String id) {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final versionId = int.tryParse(id);
    return versionId != null && store.activateChecklist(versionId)
        ? _json(200, {'active': true})
        : _json(400, {
            'error': 'La versión no está disponible para nuevas evaluaciones.',
          });
  }

  Future<Response> _createVersion(Request request) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    Map<String, dynamic> body;
    try {
      final value = jsonDecode(await request.readAsString());
      if (value is! Map<String, dynamic>) throw const FormatException();
      body = value;
    } on FormatException {
      return _json(400, {'error': 'Solicitud JSON inválida.'});
    }
    final recheck = _guard(request, write: true);
    if (recheck != null) return recheck;
    final partCode = body['partCode'];
    final version = body['version'];
    final rawItems = body['items'];
    if (partCode is! String ||
        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9._/ -]{1,63}$').hasMatch(partCode) ||
        version is! String ||
        !version.startsWith('preliminar-admin-') ||
        rawItems is! List ||
        rawItems.isEmpty ||
        rawItems.length > 500) {
      return _json(400, {
        'error': 'Código, versión preliminar e ítems válidos son obligatorios.',
      });
    }
    final items = <ChecklistItemDraft>[];
    for (final value in rawItems) {
      if (value is! Map<String, dynamic>) {
        return _json(400, {'error': 'Cada ítem debe ser un objeto JSON.'});
      }
      final fields = [
        value['code'],
        value['section'],
        value['question'],
        value['expectedEvidence'],
        value['responsibleRole'],
        value['source'],
      ];
      if (fields.any((field) => field is! String || field.trim().isEmpty) ||
          fields.any((field) => (field as String).length > 2000)) {
        return _json(400, {
          'error': 'Cada ítem requiere código, apartado, pregunta, evidencia, rol y fuente.',
        });
      }
      final sourceUrl = value['sourceUrl'];
      if (partCode == basicProfileCode) {
        final codes = (value['responsibleRole'] as String).trim().split(
          RegExp(r'[,/\s]+'),
        );
        if (codes.every((code) => code == 'CL') ||
            codes.any(
              (code) => !ProjectRole.values.any((role) => role.name == code),
            )) {
          return _json(400, {
            'error': 'Cada ítem del Perfil Básico necesita un rol interno válido: GP, LT, AN, DIS, PR o ET.',
          });
        }
      }
      if (sourceUrl != null &&
          (sourceUrl is! String || sourceUrl.length > 2048)) {
        return _json(400, {'error': 'La URL de fuente debe ser HTTPS válida.'});
      }
      if (sourceUrl is String && sourceUrl.trim().isNotEmpty) {
        final uri = Uri.tryParse(sourceUrl.trim());
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          return _json(400, {
            'error': 'La URL de fuente debe ser HTTPS válida.',
          });
        }
      }
      final rawCriteria = value['criteria'] ?? const <String, dynamic>{};
      if (rawCriteria is! Map<String, dynamic> ||
          rawCriteria.entries.any(
            (entry) =>
                !AnswerValue.values.any(
                  (value) => value.name.toUpperCase() == entry.key,
                ) ||
                entry.value is! String ||
                (entry.value as String).trim().isEmpty ||
                (entry.value as String).length > 500,
          )) {
        return _json(400, {
          'error': 'Los criterios deben corresponder a C, P, NC o NA y tener hasta 500 caracteres.',
        });
      }
      items.add(
        ChecklistItemDraft(
          code: value['code'] as String,
          process: value['section'] as String,
          question: value['question'] as String,
          expectedEvidence: value['expectedEvidence'] as String,
          responsibleRole: value['responsibleRole'] as String,
          source: value['source'] as String,
          sourceUrl: sourceUrl is String ? sourceUrl : null,
          criteria: rawCriteria.map(
            (key, text) => MapEntry(
              AnswerValue.values.byName(key.toLowerCase()),
              (text as String).trim(),
            ),
          ),
        ),
      );
    }
    try {
      final id = store.registerReviewedChecklist(
        partCode: partCode,
        version: version,
        reviewedAt: null,
        items: items,
      );
      return _json(201, {'id': id, 'reviewStatus': 'preliminary'});
    } catch (_) {
      return _json(409, {
        'error': 'No se guardó la versión. Comprueba que los códigos de ítem no estén repetidos.',
      });
    }
  }

  Response? _guard(Request request, {bool write = false}) {
    final session = security.session(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (session.user.role != UserRole.administrator) {
      return _json(403, {'error': 'Permiso de administrador requerido.'});
    }
    if (write && !security.validCsrf(request, session)) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    return null;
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

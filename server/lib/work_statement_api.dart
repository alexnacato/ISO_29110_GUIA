import 'dart:convert';
import 'dart:typed_data';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'evaluation_store.dart';
import 'request_security.dart';

class WorkStatementApi {
  WorkStatementApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler =>
      (Router()
            ..get('/api/organizations/<id>/work-statement', _get)
            ..put('/api/organizations/<id>/work-statement', _save)
            ..get('/api/organizations/<id>/work-statement/document', _document))
          .call;

  Response _get(Request request, String id) {
    final org = int.tryParse(id);
    final user = security.session(request)?.user;
    if (user == null) return Response(401);
    if (org == null || store.getOrganization(org) == null) return Response(404);
    final access = store.teams.access(user, org);
    if (!access.canRead) return Response(403);
    return _json(200, {
      'statement': store.teams.statement(org),
      'canSubmit': access.canSubmitStatement,
    });
  }

  Future<Response> _save(Request request, String id) async {
    final org = int.tryParse(id);
    final session = security.session(request);
    if (session == null) return Response(401);
    if (org == null || store.getOrganization(org) == null) return Response(404);
    if (!security.validCsrf(request, session) ||
        !store.teams.access(session.user, org).canSubmitStatement) {
      return Response(403);
    }
    const maxFile = 5 * 1024 * 1024;
    const maxBody = 7 * 1024 * 1024;
    if ((request.contentLength ?? 0) > maxBody) return Response(413);
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      if (bytes.length + chunk.length > maxBody) return Response(413);
      bytes.add(chunk);
    }
    try {
      final data = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (data is! Map<String, dynamic>) return Response(400);
      final title = data['title'];
      final description = data['description'];
      final encoded = data['document'];
      if (title is! String ||
          title.trim().length < 3 ||
          title.length > 160 ||
          description is! String ||
          description.trim().isEmpty ||
          description.length > 4000 ||
          (encoded != null && encoded is! String)) {
        return Response(400);
      }
      final document = encoded is String ? base64Decode(encoded) : null;
      if (document != null) {
        if (document.length > maxFile) return Response(413);
        if (document.length < 5 ||
            ascii.decode(document.sublist(0, 5), allowInvalid: true) !=
                '%PDF-') {
          return Response(400);
        }
      }
      final current = security.session(request);
      if (current == null) return Response(401);
      if (!security.validCsrf(request, current) ||
          !store.teams.access(current.user, org).canSubmitStatement)
        return Response(403);
      store.teams.saveStatement(
        org,
        title.trim(),
        description.trim(),
        current.user.displayName,
        document,
      );
      return _get(request, id);
    } on FormatException {
      return Response(400);
    }
  }

  Response _document(Request request, String id) {
    final org = int.tryParse(id);
    final user = security.session(request)?.user;
    if (user == null) return Response(401);
    if (org == null || store.getOrganization(org) == null) return Response(404);
    if (!store.teams.access(user, org).canRead) return Response(403);
    final document = store.teams.statementDocument(org);
    if (document == null) return Response(404);
    return Response.ok(
      document,
      headers: {
        'content-type': 'application/pdf',
        'content-disposition':
            'attachment; filename="enunciado-del-trabajo.pdf"',
        'cache-control': 'no-store',
        'x-content-type-options': 'nosniff',
      },
    );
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

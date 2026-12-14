import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';

import 'answer_api.dart';
import 'catalog_admin_api.dart';
import 'evaluation_api.dart';
import 'evaluation_store.dart';
import 'library_api.dart';
import 'report_api.dart';
import 'request_security.dart';
import 'session_api.dart';
import 'score_api.dart';
import 'user_api.dart';
import 'work_statement_api.dart';

/// Compone las rutas sobre una sola conexión de datos.
Handler createServerApp(
  EvaluationStore store, {
  bool secureCookies = true,
  String? webRoot,
}) {
  final cascade = Cascade()
      .add(SessionApi(store.auth, secureCookies: secureCookies).handler)
      .add(EvaluationApi(store).handler)
      .add(AnswerApi(store).handler)
      .add(CatalogAdminApi(store).handler)
      .add(LibraryApi(store.library, store.auth).handler)
      .add(UserApi(store.auth).handler)
      .add(WorkStatementApi(store).handler)
      .add(ReportApi(store).handler)
      .add(ScoreApi(store).handler);
  final handler = webRoot == null
      ? cascade.handler
      : cascade
            .add(createStaticHandler(webRoot, defaultDocument: 'index.html'))
            .handler;
  final security = RequestSecurity(store.auth);
  return (request) {
    final path = request.url.pathSegments;
    if (path.length < 3 || path.first != 'api') return handler(request);
    final id = int.tryParse(path[2]);
    if (id == null) return handler(request);
    final evaluation = path[1] == 'evaluations'
        ? store.getEvaluation(id)
        : null;
    final organizationId = path[1] == 'organizations'
        ? id
        : evaluation?.organizationId;
    if (organizationId == null) return handler(request);
    final user = security.session(request)?.user;
    if (user == null) return handler(request);
    final access = store.teams.access(user, organizationId);
    if (!access.canRead ||
        (access.publishedOnly && evaluation?.status == 'in_progress')) {
      return Response(403, body: 'Acceso denegado a este recurso.');
    }
    if (evaluation != null &&
        access.scopesDraft(evaluation.partCode, evaluation.status)) {
      if (path.length == 4 && path[3].startsWith('report.')) {
        return Response(403);
      }
      if (path.length >= 5 && path[3] == 'answers') {
        final itemId = int.tryParse(path[4]);
        final item = store.answers
            .itemsForVersion(evaluation.checklistVersionId)
            .where((item) => item.id == itemId)
            .firstOrNull;
        if (item == null ||
            !access.canAnswer(evaluation.partCode, item.responsibleRole)) {
          return Response(403);
        }
      }
    }
    return handler(request);
  };
}

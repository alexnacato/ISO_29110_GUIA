import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';

import 'answer_api.dart';
import 'content_api.dart';
import 'evidence_api.dart';
import 'file_evidence_api.dart';
import 'evaluation_api.dart';
import 'evaluation_store.dart';
import 'improvement_api.dart';
import 'request_security.dart';
import 'session_api.dart';
import 'score_api.dart';
import 'user_api.dart';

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
      .add(EvidenceApi(store).handler)
      .add(ContentApi(store).handler)
      .add(FileEvidenceApi(store).handler)
      .add(ImprovementApi(store).handler)
      .add(UserApi(store.auth).handler)
      .add(ScoreApi(store).handler);
  if (webRoot == null) return cascade.handler;
  final evidencePath = store.files.directoryPath;
  if (evidencePath != null) {
    final web = Directory(webRoot).absolute.path.toLowerCase();
    final private = Directory(evidencePath).absolute.path.toLowerCase();
    if (private == web || private.startsWith('$web${Platform.pathSeparator}')) {
      throw ArgumentError(
        'Los archivos de evidencia deben estar fuera de webRoot.',
      );
    }
  }
  final files = createStaticHandler(webRoot, defaultDocument: 'index.html');
  final security = RequestSecurity(store.auth);
  return cascade.add((request) {
    final path = request.url.path.toLowerCase();
    if (path == 'assets/catalog.json' ||
        path == 'assets/assets/catalog.json' ||
        path.startsWith('assets/parts/') ||
        path.startsWith('assets/assets/parts/')) {
      if (security.session(request) == null) {
        return Response(401, body: 'Sesión requerida.');
      }
    }
    return files(request);
  }).handler;
}

import 'package:shelf/shelf.dart';

import 'answer_api.dart';
import 'evaluation_api.dart';
import 'evaluation_store.dart';
import 'session_api.dart';
import 'score_api.dart';
import 'user_api.dart';

/// Compone las rutas sobre una sola conexión de datos.
Handler createServerApp(EvaluationStore store, {bool secureCookies = true}) =>
    Cascade()
        .add(SessionApi(store.auth, secureCookies: secureCookies).handler)
        .add(EvaluationApi(store).handler)
        .add(AnswerApi(store).handler)
        .add(UserApi(store.auth).handler)
        .add(ScoreApi(store).handler)
        .handler;

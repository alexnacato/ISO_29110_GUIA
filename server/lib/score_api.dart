import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'evaluation_store.dart';
import 'answer_store.dart';
import 'request_security.dart';
import 'score.dart';
import 'score_service.dart';
import 'process_classification.dart';

const academicStateNotice =
    'Los rangos son una convención académica de la actividad y no sustituyen '
    'el dictamen de un organismo certificador acreditado.';

class ScoreApi {
  ScoreApi(EvaluationStore store)
    : store = store,
      security = RequestSecurity(store.auth),
      scores = ScoreService(store);

  final RequestSecurity security;
  final EvaluationStore store;
  final ScoreService scores;

  Handler get handler {
    final router = Router()
      ..get('/api/evaluations/<id>/score', _evaluation)
      ..get('/api/organizations/<id>/score', _organization);
    return router.call;
  }

  Response _evaluation(Request request, String id) {
    final denied = _guard(request);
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
    final result = scores.forEvaluation(parsed, access: access);
    if (result == null) {
      return _json(404, {'error': 'Evaluación no encontrada.'});
    }
    return _json(200, {
      'evaluationId': result.evaluation.id,
      'partCode': result.evaluation.partCode,
      'score': _summaryJson(result.summary),
      'processes': result.processes.map(
        (name, summary) => MapEntry(name, _summaryJson(summary)),
      ),
      'notice': academicStateNotice,
    });
  }

  Response _organization(Request request, String id) {
    final denied = _guard(request);
    if (denied != null) return denied;
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    final access = store.teams.access(security.session(request)!.user, parsed);
    final result = scores.forOrganization(
      parsed,
      publishedOnly: access.publishedOnly,
      access: access,
    );
    if (result == null) {
      return _json(404, {'error': 'Organización no encontrada.'});
    }
    return _json(200, {
      'organizationId': result.organization.id,
      'averagePercent': result.averagePercent,
      'includedNorms': result.includedNorms,
      'gaps': result.gaps,
      'gapDetails': [
        for (final score in result.latest)
          for (final item in store.answers.itemsForVersion(
            score.evaluation.checklistVersionId,
          ))
            if (store.answers.getAnswer(
                  evaluationId: score.evaluation.id,
                  itemId: item.id,
                )
                case final answer?)
              if (answer.value == AnswerValue.p ||
                  answer.value == AnswerValue.nc)
                {
                  'partCode': score.evaluation.partCode,
                  'code': item.code,
                  'question': item.question,
                  'value': answer.value.name.toUpperCase(),
                  'process': processForItem(
                    score.evaluation.partCode,
                    item.code,
                    item.process,
                  ),
                  'improvementAction': answer.improvementAction,
                  'responsible': answer.responsible,
                },
      ],
      'states': result.states.map(
        (state, count) => MapEntry(state.name, count),
      ),
      'roleScores': {
        for (final part in result.latest)
          for (final role in part.roles.entries)
            role.key: _summaryJson(role.value),
      },
      'contributions': {
        for (final part in result.latest) ...part.contributions,
      },
      'distribution': {
        'C': result.latest.fold<int>(0, (sum, part) => sum + part.summary.c),
        'P': result.latest.fold<int>(0, (sum, part) => sum + part.summary.p),
        'NC': result.latest.fold<int>(0, (sum, part) => sum + part.summary.nc),
        'NA': result.latest.fold<int>(0, (sum, part) => sum + part.summary.na),
      },
      'history': [
        for (final cut
            in store
                .evaluationsForOrganization(parsed)
                .where((value) => value.status == 'finalized')
                .take(30))
          {
            'partCode': cut.partCode,
            'finalizedAt':
                cut.finalizedAt?.toIso8601String() ??
                cut.updatedAt.toIso8601String(),
            'percent': cut.scorePercent,
          },
      ],
      'latest': [
        for (final score in result.latest)
          {
            'evaluationId': score.evaluation.id,
            'partCode': score.evaluation.partCode,
            'createdAt': score.evaluation.createdAt.toIso8601String(),
            'score': _summaryJson(score.summary),
          },
      ],
      'notice': academicStateNotice,
    });
  }

  Response? _guard(Request request) => security.session(request) == null
      ? _json(401, {'error': 'Sesión requerida.'})
      : null;

  Map<String, Object?> _summaryJson(ScoreSummary score) => {
    'total': score.total,
    'C': score.c,
    'P': score.p,
    'NC': score.nc,
    'NA': score.na,
    'pending': score.pending,
    'missingEvidence': score.missingEvidence,
    'gaps': score.gaps,
    'percent': score.percent,
    'state': score.state.name,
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

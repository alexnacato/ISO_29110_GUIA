import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'evaluation_store.dart';
import 'official_sources.dart';
import 'request_security.dart';
import 'score_api.dart';
import 'score.dart';
import 'score_service.dart';

/// Exporta una evaluación persistida como CSV compatible con hojas de cálculo.
class ReportApi {
  ReportApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler =>
      (Router()..get('/api/evaluations/<id>/report.csv', _report)).call;

  Response _report(Request request, String id) {
    final session = security.session(request);
    if (session == null) return Response(401);
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) return Response(400);
    final result = ScoreService(store).forEvaluation(parsed);
    if (result == null) return Response(404);
    final evaluation = result.evaluation;
    final organization = store.getOrganization(evaluation.organizationId)!;
    final generatedAt = DateTime.now().toUtc();
    final safeOrganization = organization.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final safePart = evaluation.partCode.replaceAll(
      RegExp(r'[^A-Za-z0-9-]'),
      '-',
    );
    final filename =
        '${safeOrganization.isEmpty ? 'organizacion' : safeOrganization}-$safePart-${generatedAt.toIso8601String().substring(0, 10)}.csv';
    final answers = {
      for (final answer in store.answers.answersForEvaluation(parsed))
        answer.itemId: answer,
    };
    final rows = <List<Object?>>[
      ['Organización', organization.name],
      ['Parte', evaluation.partCode],
      ['Versión de lista', evaluation.listVersion],
      ['Catálogo oficial', officialSources[evaluation.partCode]],
      ['Evaluador', evaluation.evaluator],
      ['Fecha de evaluación', evaluation.createdAt.toIso8601String()],
      ['Generado por', session.user.displayName],
      ['Fecha de generación (UTC)', generatedAt.toIso8601String()],
      ['Porcentaje', result.summary.percent?.toStringAsFixed(1)],
      ['Estado', _stateLabel(result.summary.state)],
      ['Aviso', academicStateNotice],
      [],
      [
        'Código',
        'Proceso',
        'Pregunta',
        'Respuesta',
        'Responsable',
        'Fecha',
        'Observación',
        'Acción de mejora',
        'Enlace de evidencia',
        'Archivos de evidencia',
        'Motivo NA',
        'Fuente',
      ],
      for (final item in store.answers.itemsForVersion(
        evaluation.checklistVersionId,
      ))
        [
          item.code,
          item.process,
          item.question,
          answers[item.id]?.value.name.toUpperCase(),
          answers[item.id]?.responsible,
          answers[item.id]?.observedAt.toIso8601String(),
          answers[item.id]?.observation,
          answers[item.id]?.improvementAction,
          answers[item.id]?.evidenceUrl,
          store.answers
              .attachmentsFor(evaluation.id, item.id)
              .map((f) => f['filename'])
              .join('; '),
          answers[item.id]?.naReason,
          item.source,
        ],
    ];
    final csv =
        '\uFEFF${rows.map((row) => row.map(_cell).join(',')).join('\r\n')}\r\n';
    return Response.ok(
      csv,
      headers: {
        'content-type': 'text/csv; charset=utf-8',
        'content-disposition': 'attachment; filename="$filename"',
        'cache-control': 'no-store',
      },
    );
  }

  String _stateLabel(ApplicationState state) => switch (state) {
    ApplicationState.notStarted => 'No iniciado',
    ApplicationState.starting => 'En inicio',
    ApplicationState.progressing => 'En progreso',
    ApplicationState.nearlyCompliant => 'Casi conforme',
    ApplicationState.compliant => 'Conforme',
    ApplicationState.notApplicable => 'Sin ítems aplicables',
  };

  String _cell(Object? value) {
    var text = value?.toString() ?? '';
    if (value is String && RegExp(r'^\s*[=+@\-\t\r]').hasMatch(text)) {
      text = "'$text";
    }
    return '"${text.replaceAll('"', '""')}"';
  }
}

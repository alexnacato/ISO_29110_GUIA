import 'dart:io';
import 'dart:isolate';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'evaluation_store.dart';
import 'official_sources.dart';
import 'request_security.dart';
import 'score_api.dart';
import 'score.dart';
import 'score_service.dart';
import 'xlsx_report.dart';

/// Exporta una evaluación persistida como CSV compatible con hojas de cálculo.
class ReportApi {
  ReportApi(this.store) : security = RequestSecurity(store.auth);

  final EvaluationStore store;
  final RequestSecurity security;

  Handler get handler =>
      (Router()
            ..get('/api/evaluations/<id>/report.csv', _report)
            ..get(
              '/api/evaluations/<id>/report.xlsx',
              (request, String id) => _report(request, id, spreadsheet: true),
            )
            ..get('/api/evaluations/<id>/report.pdf', _reportPdf)
            ..get('/api/organizations/<id>/report.pdf', _organizationReport))
          .call;

  Future<pw.ThemeData> _reportTheme() async {
    Future<pw.Font> load(String name) async {
      final uri = await Isolate.resolvePackageUri(
        Uri.parse('package:iso_29110_server/assets/fonts/$name'),
      );
      if (uri == null)
        throw StateError('No se encontró la fuente del reporte.');
      final bytes = await File.fromUri(uri).readAsBytes();
      return pw.Font.ttf(
        bytes.buffer.asByteData(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    }

    return pw.ThemeData.withFont(
      base: await load('NotoSans-Regular.ttf'),
      bold: await load('NotoSans-Bold.ttf'),
    );
  }

  Future<Response> _organizationReport(Request request, String id) async {
    final session = security.session(request);
    if (session == null) return Response(401);
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) return Response(400);
    final access = store.teams.access(session.user, parsed);
    final result = ScoreService(store).forOrganization(
      parsed,
      publishedOnly: access.publishedOnly,
      access: access,
    );
    if (result == null) return Response(404);
    final now = DateTime.now().toUtc();
    final document = pw.Document(theme: await _reportTheme());
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        maxPages: 200,
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
          ),
        ),
        build: (_) => [
          pw.Text(
            'Reporte consolidado de organización',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Organización: ${result.organization.name} · Personas: ${result.organization.peopleCount} · Perfil: ${result.organization.targetProfile}',
          ),
          pw.Text(
            'Generado por: ${session.user.displayName} · Fecha UTC: ${now.toIso8601String()}',
          ),
          pw.Text(
            'Promedio de partes evaluadas: ${result.averagePercent?.toStringAsFixed(1) ?? '—'} % · Brechas: ${result.gaps}',
          ),
          pw.Text(academicStateNotice),
          pw.SizedBox(height: 12),
          pw.Text(
            'Última evaluación por parte',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          if (result.latest.isEmpty)
            pw.Text('No hay evaluaciones registradas.'),
          for (final part in result.latest) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              '${part.evaluation.partCode}: ${part.summary.percent?.toStringAsFixed(1) ?? '—'} % · ${_stateLabel(part.summary.state)} · ${part.evaluation.createdAt.toIso8601String()}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            for (final item in store.answers.itemsForVersion(
              part.evaluation.checklistVersionId,
            ))
              if (store.answers.getAnswer(
                    evaluationId: part.evaluation.id,
                    itemId: item.id,
                  )
                  case final answer?)
                if (answer.value.name == 'p' || answer.value.name == 'nc')
                  pw.Text(
                    '${item.code} (${answer.value.name.toUpperCase()}): ${item.question}\nResponsable: ${answer.responsible} · Acción: ${answer.improvementAction.isEmpty ? 'Sin acción definida' : answer.improvementAction}',
                  ),
          ],
        ],
      ),
    );
    return Response.ok(
      await document.save(),
      headers: {
        'content-type': 'application/pdf',
        'content-disposition':
            'attachment; filename="organizacion-$parsed-${now.toIso8601String().substring(0, 10)}.pdf"',
        'cache-control': 'no-store',
        'x-content-type-options': 'nosniff',
      },
    );
  }

  Future<Response> _reportPdf(Request request, String id) async {
    final session = security.session(request);
    if (session == null) return Response(401);
    final parsed = int.tryParse(id);
    if (parsed == null || parsed < 1) return Response(400);
    final result = ScoreService(store).forEvaluation(parsed);
    if (result == null) return Response(404);
    final evaluation = result.evaluation;
    final organization = store.getOrganization(evaluation.organizationId)!;
    final generatedAt = DateTime.now().toUtc();
    final answers = {
      for (final answer in store.answers.answersForEvaluation(parsed))
        answer.itemId: answer,
    };
    final items = store.answers.itemsForVersion(evaluation.checklistVersionId);
    final document = pw.Document(theme: await _reportTheme());
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        maxPages: 200,
        header: (_) => pw.Text(
          'ISO-Guía 29110 · Autoevaluación académica',
          style: pw.TextStyle(fontSize: 9, color: PdfColors.green800),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        build: (_) => [
          pw.SizedBox(height: 14),
          pw.Text(
            'Reporte de evaluación',
            style: pw.TextStyle(fontSize: 21, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Organización: ${organization.name} · Personas: ${organization.peopleCount} · Perfil: ${organization.targetProfile}',
          ),
          pw.Text(
            'Parte: ${evaluation.partCode} · Lista: ${evaluation.listVersion}',
          ),
          pw.Text(
            'Evaluador: ${evaluation.evaluator} · Fecha: ${evaluation.createdAt.toIso8601String()}',
          ),
          pw.Text(
            'Generado por: ${session.user.displayName} · Fecha UTC: ${generatedAt.toIso8601String()}',
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Cumplimiento: ${result.summary.percent?.toStringAsFixed(1) ?? '—'} % · Estado: ${_stateLabel(result.summary.state)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(academicStateNotice),
          pw.SizedBox(height: 14),
          pw.Text(
            'Resultados por apartado',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            'Las etiquetas pueden representar temas y no procesos formales.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          for (final entry in result.processes.entries)
            pw.Text(
              '${entry.key}: ${entry.value.percent?.toStringAsFixed(1) ?? '—'} % · ${_stateLabel(entry.value.state)}',
            ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Brechas y acciones de mejora',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          if (result.summary.gaps == 0) pw.Text('No hay brechas registradas.'),
          for (final item in items)
            if (answers[item.id] case final answer?)
              if (answer.value.name == 'p' || answer.value.name == 'nc')
                pw.Text(
                  '${item.code} (${answer.value.name.toUpperCase()}): ${item.question}\nAcción: ${answer.improvementAction.isEmpty ? 'Sin acción definida' : answer.improvementAction}',
                ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Preguntas y evidencias',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          for (final item in items) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              '${item.code} · ${item.process}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(item.question),
            pw.Text(
              'Resultado: ${answers[item.id]?.value.name.toUpperCase() ?? 'Sin responder'}',
            ),
            if (answers[item.id] case final answer?) ...[
              pw.Text(
                'Responsable: ${answer.responsible} · Fecha: ${answer.observedAt.toIso8601String()}',
              ),
              if (answer.observation.isNotEmpty)
                pw.Text('Observación: ${answer.observation}'),
              if (answer.improvementAction.isNotEmpty)
                pw.Text('Acción de mejora: ${answer.improvementAction}'),
              if (answer.evidenceUrl != null && answer.evidenceUrl!.isNotEmpty)
                pw.Text('Enlace de evidencia: ${answer.evidenceUrl}'),
              for (final link in store.answers.evidenceLinksFor(
                evaluation.id,
                item.id,
              ))
                pw.Text('Enlace: ${link['description']} · ${link['url']}'),
              if (answer.naReason != null && answer.naReason!.isNotEmpty)
                pw.Text('Motivo NA: ${answer.naReason}'),
              if (store.answers
                  .attachmentsFor(evaluation.id, item.id)
                  .isNotEmpty)
                pw.Text(
                  'Archivos: ${store.answers.attachmentsFor(evaluation.id, item.id).map((f) => '${f['filename']} (${f['description']})').join(', ')}',
                ),
            ],
            pw.Text('Evidencia esperada: ${item.expectedEvidence}'),
            pw.Divider(),
          ],
        ],
      ),
    );
    final safeName = organization.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final safePart = evaluation.partCode.replaceAll(
      RegExp(r'[^A-Za-z0-9-]'),
      '-',
    );
    final filename =
        '${safeName.isEmpty ? 'organizacion' : safeName}-$safePart-${generatedAt.toIso8601String().substring(0, 10)}.pdf';
    return Response.ok(
      await document.save(),
      headers: {
        'content-type': 'application/pdf',
        'content-disposition': 'attachment; filename="$filename"',
        'cache-control': 'no-store',
        'x-content-type-options': 'nosniff',
      },
    );
  }

  Response _report(Request request, String id, {bool spreadsheet = false}) {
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
        '${safeOrganization.isEmpty ? 'organizacion' : safeOrganization}-$safePart-${generatedAt.toIso8601String().substring(0, 10)}.${spreadsheet ? 'xlsx' : 'csv'}';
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
      [
        'Porcentaje',
        spreadsheet
            ? result.summary.percent
            : result.summary.percent?.toStringAsFixed(1).replaceAll('.', ','),
      ],
      ['Estado', _stateLabel(result.summary.state)],
      ['Aviso', academicStateNotice],
      [],
      [
        'Código',
        'Proceso',
        'Pregunta',
        'Respuesta',
        'Criterio específico aplicado',
        'Responsable',
        'Rol aportante',
        'Fecha',
        'Observación',
        'Acción de mejora',
        'Enlace de evidencia',
        'Enlaces adicionales',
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
          item.criteria[answers[item.id]?.value],
          answers[item.id]?.responsible,
          answers[item.id]?.contributorRole,
          answers[item.id]?.observedAt.toIso8601String(),
          answers[item.id]?.observation,
          answers[item.id]?.improvementAction,
          answers[item.id]?.evidenceUrl,
          store.answers
              .evidenceLinksFor(evaluation.id, item.id)
              .map((l) => '${l['description']}: ${l['url']}')
              .join(' | '),
          store.answers
              .attachmentsFor(evaluation.id, item.id)
              .map((f) => f['filename'])
              .join('; '),
          answers[item.id]?.naReason,
          item.source,
        ],
    ];
    final output = spreadsheet
        ? xlsxReport(rows)
        : '\uFEFF${rows.map((row) => row.map(_cell).join(';')).join('\r\n')}\r\n';
    return Response.ok(
      output,
      headers: {
        'content-type': spreadsheet
            ? 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
            : 'text/csv; charset=utf-8',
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

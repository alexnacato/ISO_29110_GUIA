import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../catalog/catalog.dart';
import '../evaluation/evaluation_client.dart';

class PdfExport {
  const PdfExport(this.fileName, this.bytes);

  final String fileName;
  final Uint8List bytes;
}

/// Usa los mismos endpoints de resultados que el tablero para evitar
/// recalcular los porcentajes en el cliente.
class ReportService {
  ReportService(this.client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final EvaluationClient client;
  final DateTime Function() _now;

  Future<PdfExport> evaluationPdf({
    required int evaluationId,
    required String generatedBy,
    required List<CatalogPart> catalogParts,
  }) async {
    final results = await Future.wait<Object>([
      client.evaluationDetail(evaluationId),
      client.score(evaluationId),
      client.gaps(evaluationId),
    ]);
    final evaluation = results[0] as EvaluationDetailRecord;
    final score = results[1] as EvaluationScoreRecord;
    final gaps = results[2] as List<ImprovementGapRecord>;
    final organization = await client.organization(evaluation.organizationId);
    final part = _part(catalogParts, evaluation.partCode);
    final generatedAt = _now();
    final document = _document();
    final fonts = await _fonts();
    document.addPage(
      _page(
        [
          _heading('Reporte de evaluación'),
          _line('Organización', organization.name),
          _line('Personas', '${organization.peopleCount}'),
          _line('Perfil objetivo', organization.targetProfile),
          _line(
            'Norma',
            'ISO/IEC ${evaluation.partCode} - ${part?.title ?? 'Título no disponible'}',
          ),
          _line('Fecha de evaluación', _date(evaluation.createdAt)),
          _line('Evaluador', evaluation.evaluator),
          _line(
            'Estado de evaluación',
            evaluation.status == 'finalized' ? 'Finalizada' : 'En curso',
          ),
          _line('Generado el', _dateTime(generatedAt)),
          _line('Generado por', generatedBy),
          pw.SizedBox(height: 16),
          _heading('Resultado'),
          _line('Cumplimiento', _percent(score.percent, score.state)),
          _line('Estado de aplicación', _state(score.state)),
          _line('Brechas', '${score.gaps}'),
          _line('Sin responder', '${score.pending}'),
          if (score.missingEvidence > 0)
            _line(
              'Evidencia pendiente',
              'Faltan evidencias en ${score.missingEvidence} ítems',
            ),
          pw.SizedBox(height: 12),
          _heading('Cumplimiento por proceso'),
          if (score.processes.isEmpty)
            pw.Text('No hay procesos evaluados.')
          else
            _table(
              ['Proceso', 'Cumplimiento', 'Estado', 'Brechas'],
              [
                for (final entry in score.processes.entries)
                  [
                    entry.key,
                    _percent(entry.value.percent, entry.value.state),
                    _state(entry.value.state),
                    '${entry.value.gaps}',
                  ],
              ],
            ),
          pw.SizedBox(height: 12),
          _heading('Brechas y acciones de mejora'),
          if (gaps.isEmpty)
            pw.Text('No se registran respuestas P o NC.')
          else
            for (final gap in gaps) ...[
              pw.Text(
                '${gap.code} - ${gap.value} - ${gap.process}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(gap.question),
              if (gap.observation.trim().isNotEmpty)
                _line('Observación', gap.observation),
              _line(
                'Acción de mejora',
                gap.action?.description ?? 'Sin acción registrada',
              ),
              if (gap.action != null) ...[
                _line('Responsable', gap.action!.owner),
                _line('Fecha límite', gap.action!.dueAt),
              ],
              pw.SizedBox(height: 9),
            ],
          if (part?.details != null) ...[
            _heading('Referencia de la norma'),
            pw.Text(part!.details!.citation),
            pw.Text(part.details!.sourceUrl.toString()),
          ],
          pw.SizedBox(height: 12),
          pw.Text(score.notice, style: const pw.TextStyle(fontSize: 9)),
        ],
        fonts.$1,
        fonts.$2,
      ),
    );
    return PdfExport(
      'reporte-${_safe(organization.name)}-${_safe(evaluation.partCode)}-'
      '${_isoDate(generatedAt)}.pdf',
      await document.save(),
    );
  }

  Future<PdfExport> organizationPdf({
    required int organizationId,
    required String generatedBy,
    required List<CatalogPart> catalogParts,
  }) async {
    final results = await Future.wait<Object>([
      client.organization(organizationId),
      client.organizationScore(organizationId),
    ]);
    final organization = results[0] as OrganizationRecord;
    final score = results[1] as OrganizationScoreRecord;
    final generatedAt = _now();
    final document = _document();
    final fonts = await _fonts();
    document.addPage(
      _page(
        [
          _heading('Reporte consolidado'),
          _line('Organización', organization.name),
          _line('Personas', '${organization.peopleCount}'),
          _line('Perfil objetivo', organization.targetProfile),
          _line('Generado el', _dateTime(generatedAt)),
          _line('Generado por', generatedBy),
          pw.SizedBox(height: 16),
          _heading('Resultado de la organización'),
          _line('Cumplimiento promedio', _percent(score.averagePercent)),
          _line('Normas incluidas en el promedio', '${score.includedParts}'),
          _line('Brechas', '${score.gaps}'),
          pw.SizedBox(height: 12),
          _heading('Estado por norma evaluada'),
          if (score.latest.isEmpty)
            pw.Text('Esta organización aún no tiene evaluaciones.')
          else
            _table(
              [
                'Norma y título',
                'Evaluada',
                'Cumplimiento',
                'Estado',
                'Brechas',
              ],
              [
                for (final part in score.latest)
                  [
                    'ISO/IEC ${part.partCode}\n${_part(catalogParts, part.partCode)?.title ?? 'Título no disponible'}',
                    _date(part.createdAt),
                    _percent(part.percent, part.state),
                    _state(part.state),
                    '${part.gaps}',
                  ],
              ],
            ),
          pw.SizedBox(height: 12),
          pw.Text(score.notice, style: const pw.TextStyle(fontSize: 9)),
        ],
        fonts.$1,
        fonts.$2,
      ),
    );
    return PdfExport(
      'reporte-${_safe(organization.name)}-consolidado-'
      '${_isoDate(generatedAt)}.pdf',
      await document.save(),
    );
  }

  CatalogPart? _part(List<CatalogPart> parts, String code) {
    for (final part in parts) {
      if (part.code == code) return part;
    }
    return null;
  }

  pw.Document _document() => pw.Document(
    title: 'Reporte de evaluación ISO/IEC 29110',
    author: 'Guía ISO/IEC 29110',
  );

  Future<(pw.Font, pw.Font)> _fonts() async => (
    pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf')),
    pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf')),
  );

  pw.MultiPage _page(List<pw.Widget> content, pw.Font regular, pw.Font bold) =>
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        build: (_) => content,
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
      );

  pw.Widget _heading(String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 7),
    child: pw.Text(
      value,
      style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
    ),
  );

  pw.Widget _line(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Text('$label: $value'),
  );

  pw.Widget _table(List<String> headers, List<List<String>> rows) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
        cellPadding: const pw.EdgeInsets.all(5),
      );

  String _percent(double? value, [String? state]) {
    if (state == 'notApplicable') return '—';
    if (value == null) return state == 'notStarted' ? '0,0 %' : '—';
    return '${value.toStringAsFixed(1).replaceAll('.', ',')} %';
  }

  String _state(String code) => switch (code) {
    'notStarted' => 'No iniciado',
    'starting' => 'En inicio',
    'progressing' => 'En progreso',
    'nearlyCompliant' => 'Casi conforme',
    'compliant' => 'Conforme',
    'notApplicable' => 'Sin ítems aplicables',
    _ => code,
  };

  String _date(DateTime value) {
    final local = value.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_date(local)} ${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String _isoDate(DateTime value) {
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  String _safe(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[áàâäã]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôöõ]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

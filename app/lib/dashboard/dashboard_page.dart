import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../catalog/catalog.dart';
import '../evaluation/evaluation_client.dart';
import '../reports/report_service.dart';
import '../session/session_client.dart';
import 'process_score_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.organizationId,
    required this.organizationName,
    this.catalogParts = const [],
    this.session,
    this.client,
    super.key,
  });

  final int organizationId;
  final String organizationName;
  final List<CatalogPart> catalogParts;
  final SessionData? session;
  final EvaluationClient? client;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  OrganizationScoreRecord? result;
  bool loading = true;
  bool failed = false;
  bool exporting = false;
  String selectedState = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (widget.client == null) client.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final loaded = await client.organizationScore(widget.organizationId);
      if (!mounted) return;
      setState(() {
        result = loaded;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  Future<void> _exportOrganization() async {
    final actor = widget.session;
    if (actor == null || exporting) return;
    setState(() => exporting = true);
    try {
      final report = await ReportService(client).organizationPdf(
        organizationId: widget.organizationId,
        generatedBy: actor.displayName,
        catalogParts: widget.catalogParts,
      );
      await Printing.sharePdf(bytes: report.bytes, filename: report.fileName);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo generar el reporte PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  String _percent(double value) =>
      '${value.toStringAsFixed(1).replaceAll('.', ',')} %';

  String _date(DateTime value) {
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _stateLabel(String state) => switch (state) {
    'notStarted' => 'No iniciado',
    'starting' => 'En inicio',
    'progressing' => 'En progreso',
    'nearlyCompliant' => 'Casi conforme',
    'compliant' => 'Conforme',
    'notApplicable' => 'Sin ítems aplicables',
    _ => state,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tablero'),
      actions: [
        if (widget.session != null)
          IconButton(
            onPressed: loading || exporting ? null : _exportOrganization,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Exportar reporte consolidado PDF',
          ),
        IconButton(
          onPressed: loading ? null : _load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar tablero',
        ),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : failed
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No se pudo cargar el tablero.'),
                TextButton(onPressed: _load, child: const Text('Reintentar')),
              ],
            ),
          )
        : _content(context, result!),
  );

  Widget _content(BuildContext context, OrganizationScoreRecord score) {
    final average = score.averagePercent;
    final latestByCode = {for (final part in score.latest) part.partCode: part};
    final titles = {
      for (final part in widget.catalogParts) part.code: part.title,
    };
    final codes = [
      ...titles.keys,
      ...latestByCode.keys.where((code) => !titles.containsKey(code)),
    ];
    final counts = <String, int>{};
    for (final code in codes) {
      final state = latestByCode[code]?.state ?? 'notStarted';
      counts[state] = (counts[state] ?? 0) + 1;
    }
    final visibleCodes = codes.where(
      (code) =>
          selectedState == 'all' ||
          (latestByCode[code]?.state ?? 'notStarted') == selectedState,
    );
    final evaluatedCount = score.latest
        .where((part) => part.state != 'notStarted')
        .length;
    final chartParts = score.latest.where(
      (part) => part.state != 'notStarted' && part.percent != null,
    );
    final gapLabel = score.gaps == 1 ? 'brecha' : 'brechas';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          widget.organizationName,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resultado de la organización',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  average == null
                      ? 'Sin resultados evaluados'
                      : _percent(average),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '$evaluatedCount normas evaluadas · ${score.gaps} $gapLabel',
                ),
                Text('${score.includedParts} incluidas en el promedio'),
                if (average != null) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (average / 100).clamp(0, 1),
                    semanticsLabel: 'Promedio de la organización',
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Normas por estado',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final state in const [
              'notStarted',
              'starting',
              'progressing',
              'nearlyCompliant',
              'compliant',
              'notApplicable',
            ])
              Chip(label: Text('${_stateLabel(state)}: ${counts[state] ?? 0}')),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Cumplimiento por norma',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (chartParts.isEmpty)
          const Text('Aún no hay resultados con porcentaje para graficar.')
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final part in chartParts) ...[
                    Text(
                      '${_displayCode(part.partCode)}: ${_percent(part.percent!)} · '
                      '${_stateLabel(part.state)}',
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (part.percent! / 100).clamp(0, 1),
                      semanticsLabel:
                          '${_displayCode(part.partCode)}: '
                          '${_percent(part.percent!)}',
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Partes registradas',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey(selectedState),
          initialValue: selectedState,
          decoration: const InputDecoration(labelText: 'Filtrar por estado'),
          items: [
            const DropdownMenuItem(
              value: 'all',
              child: Text('Todos los estados'),
            ),
            for (final state in const [
              'notStarted',
              'starting',
              'progressing',
              'nearlyCompliant',
              'compliant',
              'notApplicable',
            ])
              DropdownMenuItem(value: state, child: Text(_stateLabel(state))),
          ],
          onChanged: (value) {
            if (value != null) setState(() => selectedState = value);
          },
        ),
        const SizedBox(height: 8),
        if (score.latest.isEmpty)
          const Text('Todavía no hay evaluaciones para esta organización.'),
        if (visibleCodes.isEmpty)
          const Text('No hay partes para este filtro.')
        else
          for (final code in visibleCodes)
            _partCard(context, code, titles[code], latestByCode[code]),
        const SizedBox(height: 16),
        Text(score.notice, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  String _displayCode(String code) =>
      widget.catalogParts
          .where((part) => part.code == code)
          .firstOrNull
          ?.displayCode ??
      'ISO/IEC $code';

  Widget _partCard(
    BuildContext context,
    String code,
    String? title,
    PartScoreRecord? part,
  ) {
    final hasResult =
        part != null && part.state != 'notStarted' && part.percent != null;
    return Card(
      child: InkWell(
        onTap: part == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProcessScorePage(
                    evaluationId: part.evaluationId,
                    partCode: code,
                    session: widget.session,
                    client: client,
                  ),
                ),
              ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_displayCode(code)}${title == null ? '' : ' · $title'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (part != null) const Icon(Icons.chevron_right),
                ],
              ),
              Text(
                '${hasResult ? _percent(part.percent!) : 'Sin porcentaje'} · '
                '${_stateLabel(part?.state ?? 'notStarted')}',
              ),
              Text(
                part == null
                    ? 'Sin evaluación'
                    : 'Última evaluación: ${_date(part.createdAt)}',
              ),
              if (part != null)
                Text('${part.pending} sin responder · ${part.gaps} brechas'),
              if (hasResult) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (part.percent! / 100).clamp(0, 1),
                  semanticsLabel: 'Cumplimiento de $code',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

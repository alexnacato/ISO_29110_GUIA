import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
import '../evaluation/evaluation_client.dart';
import '../evaluation/basic_profile_roles.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.organizationId,
    required this.organizationName,
    this.client,
    super.key,
  });

  final int organizationId;
  final String organizationName;
  final EvaluationClient? client;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  OrganizationScoreRecord? result;
  bool loading = true;
  bool failed = false;
  String? selectedPart;
  String? selectedProcess;
  String? selectedValue;

  List<GapRecord> _filteredGaps(OrganizationScoreRecord score) => score
      .gapDetails
      .where(
        (gap) =>
            (selectedPart == null || gap.partCode == selectedPart) &&
            (selectedProcess == null ||
                (gap.process ?? 'Sin proceso asignado') == selectedProcess) &&
            (selectedValue == null || gap.value == selectedValue),
      )
      .toList();

  Widget _gapFilter(
    String label,
    String? value,
    Iterable<String> values,
    ValueChanged<String?> change,
  ) => SizedBox(
    width: 220,
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('Todas')),
        for (final option in (values.toSet().toList()..sort()))
          DropdownMenuItem(
            value: option,
            child: Text(option, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: change,
    ),
  );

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
        selectedPart = null;
        selectedProcess = null;
        selectedValue = null;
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

  String _percent(double value) =>
      '${value.toStringAsFixed(1).replaceAll('.', ',')} %';

  String _stateLabel(String state) => switch (state) {
    'notStarted' => 'Sin respuestas',
    'starting' => 'En inicio',
    'progressing' => 'En progreso',
    'nearlyCompliant' => 'Casi conforme',
    'compliant' => 'Conforme',
    'notApplicable' => 'Sin ítems aplicables',
    _ => state,
  };

  TagTone _stateTone(String state) => switch (state) {
    'compliant' || 'nearlyCompliant' => TagTone.ok,
    'progressing' => TagTone.warn,
    'starting' => TagTone.danger,
    _ => TagTone.neutral,
  };

  Widget _hero(OrganizationScoreRecord score) {
    final average = score.averagePercent;
    final partLabel = score.includedParts == 1
        ? 'parte evaluada'
        : 'partes evaluadas';
    final gapLabel = score.gaps == 1 ? 'brecha' : 'brechas';
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF5EE), Color(0xFFFDFBF4)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.hairline),
        boxShadow: AppTheme.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.gold.withValues(alpha: .14),
              ),
            ),
          ),
          Positioned(
            left: -70,
            bottom: -110,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.green.withValues(alpha: .10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MonoLabel(
                        'Tablero de organización',
                        color: AppTheme.green,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.organizationName,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${score.includedParts} $partLabel · ${score.gaps} $gapLabel',
                        style: const TextStyle(
                          color: AppTheme.body,
                          fontSize: 12.5,
                        ),
                      ),
                      if (average == null) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Sin resultados evaluados',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: const StatusTag('Promedio de partes'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                if (average != null)
                  _ScoreRing(value: average / 100, label: _percent(average))
                else
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surface.withValues(alpha: .7),
                      border: Border.all(color: AppTheme.hairline),
                    ),
                    child: const Icon(
                      Icons.donut_large,
                      size: 34,
                      color: AppTheme.muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _partsTable(OrganizationScoreRecord score) {
    if (score.latest.isEmpty) {
      return SurfacePanel(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: const Text(
          'Todavía no hay evaluaciones para esta organización.',
        ),
      );
    }
    return TechTable(
      head: [
        const Expanded(flex: 30, child: ColumnLabel('Parte')),
        const SizedBox(width: 110, child: ColumnLabel('Estado')),
        const Expanded(flex: 26, child: ColumnLabel('Cumplimiento')),
        const SizedBox(width: 78, child: ColumnLabel('Pend.')),
        const SizedBox(width: 66, child: ColumnLabel('Brechas')),
      ],
      rows: [
        for (final part in score.latest)
          TableRowShell(
            child: Row(
              children: [
                Expanded(
                  flex: 30,
                  child: Text(
                    'ISO/IEC ${part.partCode}',
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(
                  width: 110,
                  child: StatusTag(
                    _stateLabel(part.state),
                    tone: _stateTone(part.state),
                  ),
                ),
                Expanded(
                  flex: 26,
                  child: Text(
                    part.state != 'notStarted' && part.percent != null
                        ? _percent(part.percent!)
                        : 'Sin porcentaje',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                SizedBox(
                  width: 78,
                  child: Text(
                    '${part.pending}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                SizedBox(
                  width: 66,
                  child: Text(
                    '${part.gaps}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _gapCard(GapRecord gap) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SurfacePanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.raised,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: MonoLabel(
                    '${gap.partCode} · ${gap.code} · ${gap.value}',
                    color: AppTheme.body,
                  ),
                ),
                StatusTag(
                  gap.value,
                  tone: gap.value == 'NC'
                      ? TagTone.danger
                      : gap.value == 'P'
                      ? TagTone.warn
                      : TagTone.neutral,
                ),
              ],
            ),
          ),
          const TechRule(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gap.question,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'Responsable: ${gap.responsible}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'Proceso: ${gap.process ?? 'Sin proceso asignado'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Acción: ${gap.improvementAction.isEmpty ? 'Sin acción definida' : gap.improvementAction}',
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _content(OrganizationScoreRecord score) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1080),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _hero(score),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Última evaluación por parte',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                StatusTag('${score.latest.length}'),
              ],
            ),
            const SizedBox(height: 10),
            _partsTable(score),
            if (score.distribution.values.any((count) => count > 0)) ...[
              const SizedBox(height: 14),
              SurfacePanel(
                child: Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    for (final entry in const {
                      'C': 'Cumple',
                      'P': 'Parcial',
                      'NC': 'No cumple',
                      'NA': 'No aplica',
                    }.entries)
                      StatusTag(
                        '${entry.value}: ${score.distribution[entry.key] ?? 0}',
                        uppercase: false,
                      ),
                  ],
                ),
              ),
            ],
            if (score.roleScores.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Cumplimiento por rol del Perfil Básico',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              SurfacePanel(
                child: Column(
                  children: [
                    for (final role in basicProfileRoles.entries)
                      if (score.roleScores[role.key] case final data?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${role.value} · ${data.percent?.toStringAsFixed(1) ?? '—'}'
                                '${data.percent == null ? '' : ' %'} · ${data.pending} de ${data.total} pendientes'
                                ' · ${score.contributions[role.key] ?? 0} aportes registrados',
                              ),
                              const SizedBox(height: 5),
                              LinearProgressIndicator(
                                value: (data.percent ?? 0) / 100,
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ],
            if (score.history.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Historial de cortes finalizados',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              SurfacePanel(
                child: Column(
                  children: [
                    for (final cut in score.history)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(cut.partCode),
                        subtitle: Text(
                          MaterialLocalizations.of(context)
                              .formatMediumDate(cut.date.toLocal()),
                        ),
                        trailing: Text(
                          cut.percent == null
                              ? '—'
                              : '${cut.percent!.toStringAsFixed(1)} %',
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Brechas y acciones',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                StatusTag(
                  '${score.gapDetails.length}',
                  tone: score.gapDetails.isEmpty ? TagTone.ok : TagTone.warn,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (score.gapDetails.isNotEmpty) ...[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _gapFilter(
                    'Norma',
                    selectedPart,
                    score.gapDetails.map((g) => g.partCode),
                    (v) => setState(() => selectedPart = v),
                  ),
                  _gapFilter(
                    'Proceso',
                    selectedProcess,
                    score.gapDetails.map(
                      (g) => g.process ?? 'Sin proceso asignado',
                    ),
                    (v) => setState(() => selectedProcess = v),
                  ),
                  _gapFilter(
                    'Valor',
                    selectedValue,
                    score.gapDetails.map((g) => g.value),
                    (v) => setState(() => selectedValue = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${_filteredGaps(score).length} de ${score.gapDetails.length} brechas',
              ),
              const SizedBox(height: 10),
            ],
            if (score.gapDetails.isEmpty)
              const SurfacePanel(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                child: Text(
                  'No hay brechas registradas en las últimas evaluaciones.',
                ),
              )
            else if (_filteredGaps(score).isEmpty)
              const Text('No hay brechas que coincidan con los filtros.')
            else
              for (final gap in _filteredGaps(score)) _gapCard(gap),
            const SizedBox(height: 18),
            const TechRule(),
            const SizedBox(height: 10),
            Text(score.notice, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: 'Tablero',
      kicker: 'Resultados de la organización',
      actions: [
        IconButton(
          tooltip: 'Descargar reporte consolidado PDF',
          icon: const Icon(Icons.picture_as_pdf_outlined),
          onPressed: () async {
            final uri = Uri.base.resolve(
              '/api/organizations/${widget.organizationId}/report.pdf',
            );
            if (!await launchUrl(uri) && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No se pudo descargar el reporte.'),
                ),
              );
            }
          },
        ),
        IconButton(
          onPressed: loading ? null : _load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar tablero',
        ),
      ],
    ),
    body: loading
        ? const LoadingView(message: 'Cargando tablero')
        : failed
        ? ErrorView(message: 'No se pudo cargar el tablero.', onRetry: _load)
        : _content(result!),
  );
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 112,
    height: 112,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 112,
          height: 112,
          child: CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: 10,
            strokeCap: StrokeCap.round,
            backgroundColor: AppTheme.surface.withValues(alpha: .8),
            color: AppTheme.green,
            semanticsLabel: 'Promedio de la organización',
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.greenDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 3),
            const MonoLabel('promedio', color: AppTheme.muted),
          ],
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../evaluation/evaluation_client.dart';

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tablero'),
      actions: [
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
    final partLabel = score.includedParts == 1
        ? 'parte evaluada'
        : 'partes evaluadas';
    final gapLabel = score.gaps == 1 ? 'brecha' : 'brechas';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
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
                      '${score.includedParts} $partLabel · ${score.gaps} $gapLabel',
                    ),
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
              'Última evaluación por parte',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (score.latest.isEmpty)
              const Text('Todavía no hay evaluaciones para esta organización.')
            else
              for (final part in score.latest) _partCard(context, part),
            const SizedBox(height: 16),
            Text(
              'Brechas y acciones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (score.gapDetails.isEmpty)
              const Text(
                'No hay brechas registradas en las últimas evaluaciones.',
              )
            else
              for (final gap in score.gapDetails)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${gap.partCode} · ${gap.code} · ${gap.value}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(gap.question),
                        Text('Responsable: ${gap.responsible}'),
                        Text(
                          'Acción: ${gap.improvementAction.isEmpty ? 'Pendiente de definir' : gap.improvementAction}',
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            Text(score.notice, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _partCard(BuildContext context, PartScoreRecord part) {
    final hasResult = part.state != 'notStarted' && part.percent != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ISO/IEC ${part.partCode}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${hasResult ? _percent(part.percent!) : 'Sin porcentaje'} · ${_stateLabel(part.state)}',
            ),
            Text('${part.pending} sin responder · ${part.gaps} brechas'),
            if (hasResult) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (part.percent! / 100).clamp(0, 1),
                semanticsLabel: 'Cumplimiento de ${part.partCode}',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

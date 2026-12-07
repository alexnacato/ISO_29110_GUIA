import 'package:flutter/material.dart';

import '../evaluation/evaluation_client.dart';

class ProcessScorePage extends StatefulWidget {
  const ProcessScorePage({
    required this.evaluationId,
    required this.partCode,
    this.client,
    super.key,
  });

  final int evaluationId;
  final String partCode;
  final EvaluationClient? client;

  @override
  State<ProcessScorePage> createState() => _ProcessScorePageState();
}

class _ProcessScorePageState extends State<ProcessScorePage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  EvaluationScoreRecord? score;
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
      final loaded = await client.score(widget.evaluationId);
      if (!mounted) return;
      setState(() {
        score = loaded;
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
      title: Text('ISO/IEC ${widget.partCode}'),
      actions: [
        IconButton(
          onPressed: loading ? null : _load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar procesos',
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
                const Text('No se pudieron cargar los procesos.'),
                TextButton(onPressed: _load, child: const Text('Reintentar')),
              ],
            ),
          )
        : _content(context, score!),
  );

  Widget _content(BuildContext context, EvaluationScoreRecord result) {
    final hasResult = result.state != 'notStarted' && result.percent != null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Resultado de la parte',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          hasResult ? _percent(result.percent!) : _stateLabel(result.state),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text('${result.pending} sin responder · ${result.gaps} brechas'),
        if (hasResult) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (result.percent! / 100).clamp(0, 1),
            semanticsLabel: 'Cumplimiento de ${widget.partCode}',
          ),
        ],
        const SizedBox(height: 24),
        Text('Procesos', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (result.processes.isEmpty)
          const Text('No hay procesos asociados a esta evaluación.')
        else
          for (final entry in result.processes.entries)
            _processCard(context, entry.key, entry.value),
        const SizedBox(height: 16),
        Text(result.notice, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _processCard(
    BuildContext context,
    String name,
    ProcessScoreRecord process,
  ) {
    final hasResult = process.state != 'notStarted' && process.percent != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleMedium),
            Text(
              hasResult
                  ? '${_percent(process.percent!)} · ${_stateLabel(process.state)}'
                  : _stateLabel(process.state),
            ),
            Text('${process.pending} sin responder · ${process.gaps} brechas'),
            if (hasResult) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (process.percent! / 100).clamp(0, 1),
                semanticsLabel: 'Cumplimiento del proceso $name',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

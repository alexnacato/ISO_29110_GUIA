import 'package:flutter/material.dart';

import '../evaluation/evaluation_client.dart';
import '../session/session_client.dart';

class ProcessScorePage extends StatefulWidget {
  const ProcessScorePage({
    required this.evaluationId,
    required this.partCode,
    this.session,
    this.client,
    super.key,
  });

  final int evaluationId;
  final String partCode;
  final SessionData? session;
  final EvaluationClient? client;

  @override
  State<ProcessScorePage> createState() => _ProcessScorePageState();
}

class _ProcessScorePageState extends State<ProcessScorePage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  EvaluationScoreRecord? score;
  List<ImprovementGapRecord> gaps = const [];
  bool loading = true;
  bool failed = false;

  bool get canWrite =>
      widget.session?.role == 'administrator' ||
      widget.session?.role == 'evaluator';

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
      final loaded = await Future.wait<Object>([
        client.score(widget.evaluationId),
        client.gaps(widget.evaluationId),
      ]);
      if (!mounted) return;
      setState(() {
        score = loaded[0] as EvaluationScoreRecord;
        gaps = loaded[1] as List<ImprovementGapRecord>;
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

  Future<void> _editAction(ImprovementGapRecord gap) async {
    final draft = await showDialog<_ActionDraft>(
      context: context,
      builder: (_) => _ActionDialog(
        current: gap.action,
        defaultOwner: widget.session!.displayName,
      ),
    );
    if (draft == null || !mounted) return;
    try {
      final saved = await client.saveImprovement(
        evaluationId: widget.evaluationId,
        itemId: gap.itemId,
        description: draft.description,
        owner: draft.owner,
        dueAt: draft.dueAt,
        csrfToken: widget.session!.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        gaps = [
          for (final item in gaps) item.itemId == saved.itemId ? saved : item,
        ];
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la acción. Reintenta.'),
        ),
      );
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
        const SizedBox(height: 24),
        Text('Brechas P/NC', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (gaps.isEmpty)
          const Text('No hay respuestas P o NC en esta evaluación.')
        else
          for (final gap in gaps) _gapCard(context, gap),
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

  Widget _gapCard(BuildContext context, ImprovementGapRecord gap) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${gap.code} · ${gap.value}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${gap.process} · ${gap.question}'),
          Text('Observación: ${gap.observation}'),
          Text('Evidencia esperada: ${gap.expectedEvidence}'),
          if (gap.action == null)
            const Text('Acción pendiente')
          else ...[
            const SizedBox(height: 8),
            Text(gap.action!.description),
            Text(
              'Responsable: ${gap.action!.owner} · Fecha: ${gap.action!.dueAt}',
            ),
          ],
          if (canWrite)
            TextButton(
              onPressed: () => _editAction(gap),
              child: Text(
                gap.action == null ? 'Definir acción' : 'Editar acción',
              ),
            ),
        ],
      ),
    ),
  );
}

class _ActionDraft {
  const _ActionDraft(this.description, this.owner, this.dueAt);

  final String description;
  final String owner;
  final String dueAt;
}

class _ActionDialog extends StatefulWidget {
  const _ActionDialog({required this.defaultOwner, this.current});

  final String defaultOwner;
  final ImprovementActionRecord? current;

  @override
  State<_ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<_ActionDialog> {
  final key = GlobalKey<FormState>();
  late final description = TextEditingController(
    text: widget.current?.description ?? '',
  );
  late final owner = TextEditingController(
    text: widget.current?.owner ?? widget.defaultOwner,
  );
  late final dueAt = TextEditingController(text: widget.current?.dueAt ?? '');

  @override
  void dispose() {
    description.dispose();
    owner.dispose();
    dueAt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Acción de mejora'),
    content: SingleChildScrollView(
      child: Form(
        key: key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: description,
              maxLines: 3,
              maxLength: 2000,
              decoration: const InputDecoration(labelText: 'Acción'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Describe la acción.'
                  : null,
            ),
            TextFormField(
              controller: owner,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Responsable'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Indica el responsable.'
                  : null,
            ),
            TextFormField(
              controller: dueAt,
              decoration: const InputDecoration(
                labelText: 'Fecha (AAAA-MM-DD)',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                final date = DateTime.tryParse(text);
                if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text) ||
                    date == null ||
                    date.toIso8601String().substring(0, 10) != text) {
                  return 'Escribe una fecha válida: AAAA-MM-DD.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (!key.currentState!.validate()) return;
          Navigator.pop(
            context,
            _ActionDraft(
              description.text.trim(),
              owner.text.trim(),
              dueAt.text.trim(),
            ),
          );
        },
        child: const Text('Guardar acción'),
      ),
    ],
  );
}

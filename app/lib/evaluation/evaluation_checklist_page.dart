import 'package:flutter/material.dart';

import '../session/session_client.dart';
import 'evaluation_client.dart';
import 'evidence_links_dialog.dart';
import 'evidence_files_dialog.dart';

class EvaluationChecklistPage extends StatefulWidget {
  const EvaluationChecklistPage({
    required this.evaluation,
    required this.session,
    this.client,
    this.partLabel,
    super.key,
  });

  final EvaluationRecord evaluation;
  final SessionData session;
  final EvaluationClient? client;
  final String? partLabel;

  @override
  State<EvaluationChecklistPage> createState() =>
      _EvaluationChecklistPageState();
}

class _EvaluationChecklistPageState extends State<EvaluationChecklistPage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  late EvaluationRecord evaluation = widget.evaluation;
  List<ChecklistItemRecord> items = const [];
  Map<int, AnswerRecord> answers = const {};
  EvaluationScoreRecord? score;
  bool loading = true;
  bool finalizing = false;
  String? error;

  bool get canEdit =>
      !finalizing &&
      evaluation.status == 'in_progress' &&
      (widget.session.role == 'administrator' ||
          widget.session.role == 'evaluator');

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
      error = null;
    });
    try {
      final values = await Future.wait<Object>([
        client.items(widget.evaluation.id),
        client.answers(widget.evaluation.id),
        client.score(widget.evaluation.id),
      ]);
      if (!mounted) return;
      final loadedAnswers = values[1] as List<AnswerRecord>;
      setState(() {
        items = values[0] as List<ChecklistItemRecord>;
        answers = {for (final answer in loadedAnswers) answer.itemId: answer};
        score = values[2] as EvaluationScoreRecord;
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo abrir esta evaluación.';
        });
      }
    }
  }

  Future<void> _edit(ChecklistItemRecord item) async {
    final draft = await showDialog<_AnswerDraft>(
      context: context,
      builder: (_) => _AnswerDialog(
        item: item,
        current: answers[item.id],
        defaultResponsible: widget.session.displayName,
      ),
    );
    if (draft == null || !mounted) return;
    await _saveAnswer(item, draft);
  }

  Future<void> _manageEvidence(ChecklistItemRecord item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => EvidenceLinksDialog(
        evaluationId: widget.evaluation.id,
        itemId: item.id,
        client: client,
        canEdit: canEdit,
        csrfToken: widget.session.csrfToken,
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _manageFiles(ChecklistItemRecord item) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => EvidenceFilesDialog(
        evaluationId: widget.evaluation.id,
        itemId: item.id,
        client: client,
        canEdit: canEdit,
        csrfToken: widget.session.csrfToken,
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _quickAnswer(ChecklistItemRecord item, String value) =>
      _saveAnswer(
        item,
        _AnswerDraft(
          value: value,
          responsible:
              answers[item.id]?.responsible ?? widget.session.displayName,
          observation: answers[item.id]?.observation ?? '',
          evidenceUrl: answers[item.id]?.evidenceUrl,
          naReason: value == 'NA' ? answers[item.id]?.naReason : null,
        ),
      );

  Future<void> _saveAnswer(ChecklistItemRecord item, _AnswerDraft draft) async {
    setState(() => loading = true);
    try {
      final saved = await client.saveAnswer(
        evaluationId: widget.evaluation.id,
        itemId: item.id,
        value: draft.value,
        responsible: draft.responsible,
        observedAt: DateTime.now(),
        observation: draft.observation,
        evidenceUrl: draft.evidenceUrl,
        naReason: draft.naReason,
        csrfToken: widget.session.csrfToken,
      );
      final updatedScore = await client.score(widget.evaluation.id);
      if (!mounted) return;
      setState(() {
        answers = {...answers, item.id: saved};
        score = updatedScore;
        loading = false;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo guardar la respuesta. Revisa sus datos.';
        });
      }
    }
  }

  Future<void> _finalize() async {
    if (!canEdit) return;
    final pending = score?.pending ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar evaluación'),
        content: Text(
          'La evaluación quedará en solo lectura. Para registrar avances '
          'posteriores deberás iniciar otra evaluación.'
          '${pending == 0 ? '' : ' Hay $pending ${pending == 1 ? 'ítem sin responder' : 'ítems sin responder'}.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => finalizing = true);
    try {
      final finalized = await client.finalizeEvaluation(
        evaluationId: evaluation.id,
        csrfToken: widget.session.csrfToken,
      );
      if (!mounted) return;
      setState(() => evaluation = finalized);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Evaluación finalizada.')));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo finalizar la evaluación.')),
        );
      }
    } finally {
      if (mounted) setState(() => finalizing = false);
    }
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
      title: Text(widget.partLabel ?? 'ISO/IEC ${evaluation.partCode}'),
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error!),
                TextButton(onPressed: _load, child: const Text('Reintentar')),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (score != null) ...[
                if (evaluation.status == 'finalized')
                  const Text('Evaluación finalizada · solo lectura')
                else if (canEdit || finalizing)
                  FilledButton.icon(
                    onPressed: finalizing ? null : _finalize,
                    icon: const Icon(Icons.task_alt),
                    label: const Text('Finalizar evaluación'),
                  ),
                Text(
                  '${score!.percent?.toStringAsFixed(1) ?? '—'} % · '
                  '${_stateLabel(score!.state)}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  '${score!.pending} sin responder · '
                  '${score!.gaps} brechas · '
                  '${score!.missingEvidence} C sin evidencia',
                ),
                const SizedBox(height: 8),
                Text(score!.notice),
                const SizedBox(height: 24),
              ],
              if (items.isEmpty)
                const Text('Esta lista no tiene ítems revisados.')
              else
                for (final item in items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.code} · ${item.process}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(item.question),
                          const SizedBox(height: 8),
                          Text('Evidencia esperada: ${item.expectedEvidence}'),
                          Text('Rol responsable: ${item.responsibleRole}'),
                          Text('Fuente: ${item.source}'),
                          const SizedBox(height: 8),
                          Text(
                            'Respuesta: ${answers[item.id]?.value ?? 'Sin responder'}',
                          ),
                          if (answers[item.id] case final answer?) ...[
                            Text('Responsable: ${answer.responsible}'),
                            Text(
                              'Fecha: ${answer.observedAt.toLocal().toString().substring(0, 16)}',
                            ),
                            if (answer.observation.isNotEmpty)
                              Text('Observación: ${answer.observation}'),
                            if (answer.evidenceUrl != null)
                              Text('Evidencia: ${answer.evidenceUrl}'),
                            if (answer.naReason != null)
                              Text('Motivo NA: ${answer.naReason}'),
                            TextButton.icon(
                              onPressed: () => _manageEvidence(item),
                              icon: const Icon(Icons.link),
                              label: const Text('Enlaces de evidencia'),
                            ),
                            TextButton.icon(
                              onPressed: () => _manageFiles(item),
                              icon: const Icon(Icons.attach_file),
                              label: const Text('Archivos de evidencia'),
                            ),
                          ],
                          if (canEdit) ...[
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final option in const [
                                  ('C', 'Cumple'),
                                  ('P', 'Parcial'),
                                  ('NC', 'No cumple'),
                                  ('NA', 'No aplica'),
                                ])
                                  OutlinedButton(
                                    onPressed: () =>
                                        _quickAnswer(item, option.$1),
                                    child: Text(option.$2),
                                  ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => _edit(item),
                              child: Text(
                                answers.containsKey(item.id)
                                    ? 'Editar detalles y evidencia'
                                    : 'Añadir detalles y evidencia',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
            ],
          ),
  );
}

class _AnswerDraft {
  const _AnswerDraft({
    required this.value,
    required this.responsible,
    required this.observation,
    required this.evidenceUrl,
    required this.naReason,
  });

  final String value;
  final String responsible;
  final String observation;
  final String? evidenceUrl;
  final String? naReason;
}

class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog({
    required this.item,
    required this.current,
    required this.defaultResponsible,
  });

  final ChecklistItemRecord item;
  final AnswerRecord? current;
  final String defaultResponsible;

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  final key = GlobalKey<FormState>();
  late String value = widget.current?.value ?? 'C';
  late final responsible = TextEditingController(
    text: widget.current?.responsible ?? widget.defaultResponsible,
  );
  late final observation = TextEditingController(
    text: widget.current?.observation ?? '',
  );
  late final evidence = TextEditingController(
    text: widget.current?.evidenceUrl ?? '',
  );
  late final naReason = TextEditingController(
    text: widget.current?.naReason ?? '',
  );

  @override
  void dispose() {
    responsible.dispose();
    observation.dispose();
    evidence.dispose();
    naReason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Responder ${widget.item.code}'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: value,
                decoration: const InputDecoration(labelText: 'Resultado'),
                items: const [
                  DropdownMenuItem(value: 'C', child: Text('Cumple (C)')),
                  DropdownMenuItem(value: 'P', child: Text('Parcial (P)')),
                  DropdownMenuItem(value: 'NC', child: Text('No cumple (NC)')),
                  DropdownMenuItem(value: 'NA', child: Text('No aplica (NA)')),
                ],
                onChanged: (selected) {
                  if (selected != null) setState(() => value = selected);
                },
              ),
              TextFormField(
                controller: responsible,
                decoration: const InputDecoration(labelText: 'Responsable'),
                validator: (text) => text == null || text.trim().isEmpty
                    ? 'Escribe el responsable.'
                    : null,
              ),
              TextFormField(
                controller: observation,
                decoration: const InputDecoration(labelText: 'Observación'),
                maxLines: 2,
              ),
              TextFormField(
                controller: evidence,
                decoration: const InputDecoration(
                  labelText: 'Enlace de evidencia HTTP(S) (opcional)',
                ),
                validator: (text) {
                  if (text == null || text.trim().isEmpty) return null;
                  final uri = Uri.tryParse(text.trim());
                  return uri == null ||
                          !const {'http', 'https'}.contains(uri.scheme) ||
                          uri.host.isEmpty
                      ? 'Escribe un enlace HTTP o HTTPS válido.'
                      : null;
                },
              ),
              if (value == 'NA')
                TextFormField(
                  controller: naReason,
                  decoration: const InputDecoration(labelText: 'Motivo de NA'),
                ),
            ],
          ),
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
            _AnswerDraft(
              value: value,
              responsible: responsible.text.trim(),
              observation: observation.text.trim(),
              evidenceUrl: evidence.text.trim(),
              naReason: value == 'NA' ? naReason.text.trim() : null,
            ),
          );
        },
        child: const Text('Guardar respuesta'),
      ),
    ],
  );
}

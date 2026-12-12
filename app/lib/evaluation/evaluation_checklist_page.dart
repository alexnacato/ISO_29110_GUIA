import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../session/session_client.dart';
import 'evaluation_client.dart';

class EvaluationChecklistPage extends StatefulWidget {
  const EvaluationChecklistPage({
    required this.evaluation,
    required this.session,
    this.client,
    super.key,
  });

  final EvaluationRecord evaluation;
  final SessionData session;
  final EvaluationClient? client;

  @override
  State<EvaluationChecklistPage> createState() =>
      _EvaluationChecklistPageState();
}

class _EvaluationChecklistPageState extends State<EvaluationChecklistPage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  List<ChecklistItemRecord> items = const [];
  Map<int, AnswerRecord> answers = const {};
  EvaluationScoreRecord? score;
  bool loading = true;
  String? error;
  bool finalizedHere = false;
  String itemFilter = 'all';

  List<ChecklistItemRecord> get visibleItems => items.where((item) {
    final value = answers[item.id]?.value;
    return switch (itemFilter) {
      'pending' => value == null,
      'gaps' => value == 'P' || value == 'NC',
      _ => true,
    };
  }).toList();

  bool get canEdit =>
      !finalizedHere &&
      widget.evaluation.status == 'in_progress' &&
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

  Future<void> _finalize() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar evaluación'),
        content: const Text(
          'Después de finalizar no se podrán modificar las respuestas. ¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar finalización'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => loading = true);
    try {
      await client.finalizeEvaluation(
        widget.evaluation.id,
        widget.session.csrfToken,
      );
      if (mounted) {
        setState(() {
          finalizedHere = true;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo finalizar la evaluación.';
        });
      }
    }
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

  Future<void> _attachments(ChecklistItemRecord item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AttachmentsDialog(
        client: client,
        evaluationId: widget.evaluation.id,
        item: item,
        csrfToken: widget.session.csrfToken,
        canEdit: canEdit,
      ),
    );
    if (!mounted) return;
    await _load();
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
          improvementAction: answers[item.id]?.improvementAction ?? '',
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
        improvementAction: draft.improvementAction,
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
      title: Text('ISO/IEC ${widget.evaluation.partCode}'),
      actions: [
        IconButton(
          tooltip: 'Descargar reporte CSV',
          icon: const Icon(Icons.download_outlined),
          onPressed: () async {
            final uri = Uri.base.resolve(
              '/api/evaluations/${widget.evaluation.id}/report.csv',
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
      ],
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
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Autoevaluación académica: una revisión interna de la lista no confirma que cubra todas las tareas normativas ni constituye una certificación.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (widget.evaluation.listVersion.contains('parcial') ||
                      widget.evaluation.listVersion.contains('preliminar')) ...[
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Lista parcial o preliminar: el resultado solo cubre los ítems disponibles; faltan tareas por verificar.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (canEdit)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _finalize,
                        icon: const Icon(Icons.task_alt),
                        label: const Text('Finalizar evaluación'),
                      ),
                    )
                  else if (finalizedHere ||
                      widget.evaluation.status == 'finalized')
                    const Text('Evaluación finalizada'),
                  const SizedBox(height: 16),
                  if (score != null) ...[
                    Text(
                      'Avance de respuestas: ${items.length - score!.pending} de ${items.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 9,
                        semanticsLabel: 'Progreso de respuestas',
                        value: items.isEmpty
                            ? 0
                            : ((items.length - score!.pending) / items.length)
                                  .clamp(0.0, 1.0),
                      ),
                    ),
                    const SizedBox(height: 16),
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
                  if (items.isNotEmpty) ...[
                    Text(
                      'Preguntas',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Selecciona una respuesta. Después puedes añadir evidencia y detalles.',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final filter in const [
                          ('all', 'Todas'),
                          ('pending', 'Sin responder'),
                          ('gaps', 'Por mejorar'),
                        ])
                          ChoiceChip(
                            label: Text(filter.$2),
                            selected: itemFilter == filter.$1,
                            onSelected: (_) =>
                                setState(() => itemFilter = filter.$1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${visibleItems.length} de ${items.length} preguntas',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (items.isEmpty)
                    const Text('Esta lista no tiene ítems revisados.')
                  else if (visibleItems.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No hay preguntas en este filtro. Elige “Todas” para ver la lista completa.',
                      ),
                    )
                  else
                    for (final item in visibleItems)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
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
                              Text(
                                'Evidencia esperada: ${item.expectedEvidence}',
                              ),
                              Text('Rol responsable: ${item.responsibleRole}'),
                              Text('Fuente: ${item.source}'),
                              if (item.sourceUrl != null)
                                TextButton.icon(
                                  onPressed: () =>
                                      launchUrl(Uri.parse(item.sourceUrl!)),
                                  icon: const Icon(Icons.open_in_new, size: 18),
                                  label: const Text(
                                    'Consultar catálogo oficial',
                                  ),
                                ),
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
                                if (answer.improvementAction.isNotEmpty)
                                  Text(
                                    'Acción de mejora: ${answer.improvementAction}',
                                  ),
                                if (answer.evidenceUrl != null)
                                  Text('Evidencia: ${answer.evidenceUrl}'),
                                if (answer.naReason != null)
                                  Text('Motivo NA: ${answer.naReason}'),
                                TextButton.icon(
                                  onPressed: () => _attachments(item),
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
                                        style:
                                            answers[item.id]?.value == option.$1
                                            ? OutlinedButton.styleFrom(
                                                backgroundColor: Theme.of(
                                                  context,
                                                ).colorScheme.primaryContainer,
                                                foregroundColor:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                side: BorderSide(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                              )
                                            : null,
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
            ),
          ),
  );
}

class _AttachmentsDialog extends StatefulWidget {
  const _AttachmentsDialog({
    required this.client,
    required this.evaluationId,
    required this.item,
    required this.csrfToken,
    required this.canEdit,
  });
  final EvaluationClient client;
  final int evaluationId;
  final ChecklistItemRecord item;
  final String csrfToken;
  final bool canEdit;
  @override
  State<_AttachmentsDialog> createState() => _AttachmentsDialogState();
}

class _AttachmentsDialogState extends State<_AttachmentsDialog> {
  List<AttachmentRecord> files = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final loaded = await widget.client.attachments(
        widget.evaluationId,
        widget.item.id,
      );
      if (mounted) {
        setState(() {
          files = loaded;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudieron cargar los archivos.';
        });
      }
    }
  }

  Future<void> _upload() async {
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'png',
          'jpg',
          'jpeg',
          'txt',
          'csv',
          'xlsx',
          'docx',
        ],
      );
      if (selection.isEmpty || !mounted) return;
      final file = selection.single;
      final size = await file.length();
      if (!mounted) return;
      if (size == null || size == 0 || size > 5 * 1024 * 1024) {
        setState(() => error = 'Selecciona un archivo de hasta 5 MB.');
        return;
      }
      setState(() {
        loading = true;
        error = null;
      });
      await widget.client.uploadAttachment(
        evaluationId: widget.evaluationId,
        itemId: widget.item.id,
        filename: file.name,
        bytes: await file.readAsBytes(),
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo adjuntar el archivo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Evidencias · ${widget.item.code}'),
    content: SizedBox(
      width: 480,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) Text(error!),
                  if (files.isEmpty) const Text('No hay archivos adjuntos.'),
                  for (final file in files)
                    ListTile(
                      title: Text(file.filename),
                      subtitle: Text('${file.size} bytes'),
                      trailing: IconButton(
                        tooltip: 'Descargar evidencia',
                        icon: const Icon(Icons.download_outlined),
                        onPressed: () => launchUrl(
                          widget.client.attachmentUrl(
                            widget.evaluationId,
                            widget.item.id,
                            file.id,
                          ),
                        ),
                      ),
                    ),
                  if (widget.canEdit)
                    TextButton.icon(
                      onPressed: _upload,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Adjuntar archivo'),
                    ),
                ],
              ),
            ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cerrar'),
      ),
    ],
  );
}

class _AnswerDraft {
  const _AnswerDraft({
    required this.value,
    required this.responsible,
    required this.observation,
    required this.evidenceUrl,
    required this.naReason,
    required this.improvementAction,
  });

  final String value;
  final String responsible;
  final String observation;
  final String? evidenceUrl;
  final String? naReason;
  final String improvementAction;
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
  late final improvementAction = TextEditingController(
    text: widget.current?.improvementAction ?? '',
  );

  @override
  void dispose() {
    responsible.dispose();
    observation.dispose();
    evidence.dispose();
    naReason.dispose();
    improvementAction.dispose();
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
                controller: improvementAction,
                decoration: const InputDecoration(
                  labelText: 'Acción de mejora',
                ),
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
              improvementAction: improvementAction.text.trim(),
            ),
          );
        },
        child: const Text('Guardar respuesta'),
      ),
    ],
  );
}

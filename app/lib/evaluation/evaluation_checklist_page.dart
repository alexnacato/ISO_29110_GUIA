import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
import '../session/session_client.dart';
import 'basic_profile_roles.dart';
import 'evaluation_client.dart';
import 'evaluation_parameters.dart';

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
  bool saving = false;
  String? error;
  bool finalizedHere = false;
  String itemFilter = 'all';
  String? roleFilter;

  List<ChecklistItemRecord> get visibleItems => items.where((item) {
    if (roleFilter != null && !item.projectRoles.contains(roleFilter)) {
      return false;
    }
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
    final current = score;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar evaluación'),
        content: Text(
          'Este corte quedará disponible para consulta y sus respuestas ya no se podrán modificar.'
          '${current != null && (current.pending > 0 || current.missingEvidence > 0) ? '\n\nQuedan ${current.pending} preguntas sin responder y ${current.missingEvidence} respuestas «Cumple» sin evidencia.' : ''}',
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

  Future<void> _edit(ChecklistItemRecord item, {String? selectedResult}) async {
    final draft = await showDialog<_AnswerDraft>(
      context: context,
      builder: (_) => _AnswerDialog(
        item: item,
        current: answers[item.id],
        selectedResult: selectedResult,
      ),
    );
    if (draft == null || !mounted) return;
    await _saveAnswer(item, draft);
  }

  Future<void> _attachments(ChecklistItemRecord item) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AttachmentsDialog(
        client: client,
        evaluationId: widget.evaluation.id,
        item: item,
        csrfToken: widget.session.csrfToken,
        canEdit: canEdit && item.canEdit,
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _saveAnswer(ChecklistItemRecord item, _AnswerDraft draft) async {
    setState(() => saving = true);
    try {
      final saved = await client.saveAnswer(
        evaluationId: widget.evaluation.id,
        itemId: item.id,
        value: draft.value,
        responsible: draft.responsible,
        observedAt: draft.observedAt,
        observation: draft.observation,
        evidenceUrl: draft.evidenceUrl,
        naReason: draft.naReason,
        improvementAction: draft.improvementAction,
        contributorRole: draft.contributorRole,
        csrfToken: widget.session.csrfToken,
      );
      final updatedScore = await client.score(widget.evaluation.id);
      if (!mounted) return;
      setState(() {
        answers = {...answers, item.id: saved};
        score = updatedScore;
        saving = false;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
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

  TagTone _stateTone(String state) => switch (state) {
    'compliant' => TagTone.ok,
    'nearlyCompliant' => TagTone.ok,
    'progressing' => TagTone.warn,
    'starting' => TagTone.danger,
    _ => TagTone.neutral,
  };

  Widget _notice(String text, {Color? color, Color? border, IconData? icon}) =>
      SurfacePanel(
        color: color ?? AppTheme.surface,
        borderColor: border ?? AppTheme.hairline,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppTheme.warn),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      );

  Widget _scoreBand() {
    final current = score;
    if (current == null) return const SizedBox.shrink();
    final percentText = current.percent?.toStringAsFixed(1) ?? '—';
    final total = items.length;
    final answered = total - current.pending;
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
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MonoLabel(
                      'Cumplimiento actual',
                      color: AppTheme.green,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$percentText % · ${_stateLabel(current.state)}',
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.06,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
              ),
              StatusTag(
                _stateLabel(current.state),
                tone: _stateTone(current.state),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TechProgress(value: total == 0 ? 0 : answered / total),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricChip('Avance: $answered de $total'),
              _MetricChip('${current.pending} sin responder'),
              _MetricChip('${current.gaps} brechas'),
              _MetricChip('${current.missingEvidence} C sin evidencia'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickButton(ChecklistItemRecord item, String value, String label) {
    final active = answers[item.id]?.value == value;
    final tone = switch (value) {
      'C' => AppTheme.greenDark,
      'P' => AppTheme.warn,
      'NC' => AppTheme.danger,
      _ => AppTheme.body,
    };
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: active
            ? tone.withValues(alpha: .12)
            : AppTheme.surface,
        foregroundColor: active ? tone : AppTheme.body,
        side: BorderSide(
          color: active ? tone : AppTheme.hairline,
          width: active ? 1.4 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      onPressed: saving ? null : () => _edit(item, selectedResult: value),
      child: Text(label),
    );
  }

  Widget _itemCard(ChecklistItemRecord item) {
    final answer = answers[item.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
                      '${item.code} · ${item.process}',
                      color: AppTheme.body,
                    ),
                  ),
                  if (answer != null)
                    StatusTag(
                      answer.value,
                      tone: switch (answer.value) {
                        'C' => TagTone.ok,
                        'P' => TagTone.warn,
                        'NC' => TagTone.danger,
                        _ => TagTone.neutral,
                      },
                    )
                  else
                    const StatusTag('Sin responder', tone: TagTone.warn),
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
                    item.question,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: 14.5, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 18,
                    runSpacing: 6,
                    children: [
                      Text(
                        'Evidencia esperada: ${item.expectedEvidence}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Rol responsable: ${item.responsibleRole}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Fuente: ${item.source}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (item.sourceUrl != null)
                    TextButton.icon(
                      onPressed: () => launchUrl(Uri.parse(item.sourceUrl!)),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Consultar catálogo oficial'),
                    ),
                  const SizedBox(height: 8),
                  const TechRule(),
                  const SizedBox(height: 10),
                  Text(
                    'Respuesta: ${answer?.value ?? 'Sin responder'}',
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (answer != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Responsable: ${answer.responsible}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (answer.contributorRole case final role?)
                      Text(
                        'Aporte registrado como ${basicProfileRoles[role] ?? role}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    Text(
                      'Fecha: ${answer.observedAt.toLocal().toString().substring(0, 16)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (answer.observation.isNotEmpty)
                      Text(
                        'Observación: ${answer.observation}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (answer.improvementAction.isNotEmpty)
                      Text(
                        'Acción de mejora: ${answer.improvementAction}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (answer.evidenceUrl != null)
                      Text(
                        'Evidencia: ${answer.evidenceUrl}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (answer.naReason != null)
                      Text(
                        'Motivo NA: ${answer.naReason}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    TextButton.icon(
                      onPressed: () => _attachments(item),
                      icon: const Icon(Icons.attach_file, size: 16),
                      label: const Text('Archivos de evidencia'),
                    ),
                  ],
                  if (canEdit && item.canEdit) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _quickButton(item, 'C', 'Cumple'),
                        _quickButton(item, 'P', 'Parcial'),
                        _quickButton(item, 'NC', 'No cumple'),
                        _quickButton(item, 'NA', 'No aplica'),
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
          ],
        ),
      ),
    );
  }

  Widget _content() {
    final current = score;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _notice(
                'Autoevaluación académica. El resultado se calcula con las '
                'preguntas de esta lista.',
                icon: Icons.verified_user_outlined,
              ),
              if (canEdit && widget.evaluation.canFinalize) ...[
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _finalize,
                    icon: const Icon(Icons.task_alt, size: 18),
                    label: const Text('Finalizar evaluación'),
                  ),
                ),
              ] else if (finalizedHere ||
                  widget.evaluation.status == 'finalized') ...[
                const SizedBox(height: 14),
                const SurfacePanel(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: AppTheme.greenSoft,
                  borderColor: AppTheme.green,
                  child: Row(
                    children: [
                      Icon(Icons.task_alt, size: 18, color: AppTheme.greenDark),
                      SizedBox(width: 8),
                      Text(
                        'Evaluación finalizada',
                        style: TextStyle(
                          color: AppTheme.greenDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (current != null) ...[
                _scoreBand(),
                const SizedBox(height: 10),
                const SurfacePanel(
                  padding: EdgeInsets.zero,
                  child: Material(
                    type: MaterialType.transparency,
                    child: _EvaluationRubric(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  current.notice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Preguntas',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (items.isNotEmpty) StatusTag('${visibleItems.length}'),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                canEdit
                    ? 'Responde las preguntas habilitadas y añade la evidencia correspondiente.'
                    : 'Consulta las respuestas y sus evidencias.',
              ),
              if (items.any((item) => item.projectRoles.isNotEmpty)) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: roleFilter ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Rol del Perfil Básico',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Todos los roles'),
                    ),
                    for (final role in basicProfileRoles.entries)
                      DropdownMenuItem(
                        value: role.key,
                        child: Text('${role.key} · ${role.value}'),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => roleFilter = value == '' ? null : value),
                ),
              ],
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
                      onSelected: (_) => setState(() => itemFilter = filter.$1),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${visibleItems.length} de ${items.length} preguntas',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const SurfacePanel(
                  padding: EdgeInsets.all(18),
                  child: Text('Esta lista no tiene ítems revisados.'),
                )
              else if (visibleItems.isEmpty)
                const EmptyState(
                  icon: Icons.filter_alt_off_outlined,
                  title: 'No hay preguntas que coincidan con los filtros.',
                )
              else
                for (final item in visibleItems) _itemCard(item),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: 'ISO/IEC ${widget.evaluation.partCode}',
      kicker: 'Protocolo de evaluación',
      actions: [
        if (widget.evaluation.canExport || finalizedHere)
          PopupMenuButton<String>(
            tooltip: 'Descargar reporte',
            icon: const Icon(Icons.download_outlined),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pdf', child: Text('PDF')),
              PopupMenuItem(value: 'xlsx', child: Text('Excel (XLSX)')),
              PopupMenuItem(value: 'csv', child: Text('CSV')),
            ],
            onSelected: (format) async {
              final uri = Uri.base.resolve(
                '/api/evaluations/${widget.evaluation.id}/report.$format',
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
        ? const LoadingView(message: 'Abriendo evaluación')
        : error != null
        ? ErrorView(message: error!, onRetry: _load)
        : Stack(
            children: [
              Positioned.fill(child: _content()),
              if (saving)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            ],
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
  static const _maxFileSize = 10 * 1024 * 1024;
  List<AttachmentRecord> files = [];
  List<EvidenceLinkRecord> links = [];
  final description = TextEditingController();
  final linkUrl = TextEditingController();
  final linkDescription = TextEditingController();
  PlatformFile? selectedFile;
  bool loading = true;
  bool picking = false;
  bool uploading = false;
  String? error;
  String? fileError;
  String? savedFilename;
  bool get fileBusy => picking || uploading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    description.dispose();
    linkUrl.dispose();
    linkDescription.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final loaded = await Future.wait<Object>([
        widget.client.attachments(widget.evaluationId, widget.item.id),
        widget.client.evidenceLinks(widget.evaluationId, widget.item.id),
      ]);
      if (mounted) {
        setState(() {
          files = loaded[0] as List<AttachmentRecord>;
          links = loaded[1] as List<EvidenceLinkRecord>;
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

  Future<void> _addLink() async {
    final url = Uri.tryParse(linkUrl.text.trim());
    if (url == null ||
        !const {'http', 'https'}.contains(url.scheme) ||
        url.host.isEmpty ||
        linkDescription.text.trim().isEmpty) {
      setState(() => error = 'Escribe un enlace HTTP(S) y una descripción.');
      return;
    }
    try {
      await widget.client.addEvidenceLink(
        widget.evaluationId,
        widget.item.id,
        url.toString(),
        linkDescription.text.trim(),
        widget.csrfToken,
      );
      if (!mounted) return;
      linkUrl.clear();
      linkDescription.clear();
      await _load();
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo añadir el enlace.');
    }
  }

  Future<void> _deleteLink(EvidenceLinkRecord link) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar enlace'),
        content: Text('¿Eliminar la evidencia «${link.description}»?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await widget.client.deleteEvidenceLink(
        widget.evaluationId,
        widget.item.id,
        link.id,
        widget.csrfToken,
      );
      if (mounted) await _load();
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo eliminar el enlace.');
    }
  }

  Future<void> _selectFile() async {
    setState(() {
      picking = true;
      fileError = null;
      savedFilename = null;
    });
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'xlsx', 'docx'],
      );
      if (selection.isEmpty || !mounted) return;
      final file = selection.single;
      final size = await file.length();
      if (!mounted) return;
      setState(() {
        selectedFile = null;
        if (size == null || size == 0 || size > _maxFileSize) {
          fileError = 'Selecciona un archivo no vacío de hasta 10 MB.';
        } else {
          selectedFile = file;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => fileError = 'No se pudo seleccionar el archivo.');
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> _upload() async {
    final file = selectedFile;
    if (file == null || uploading) return;
    final detail = description.text.trim();
    if (detail.isEmpty) {
      setState(() => fileError = 'Describe qué demuestra el archivo.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      uploading = true;
      fileError = null;
    });
    try {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty || bytes.length > _maxFileSize) {
        setState(
          () => fileError = 'Selecciona un archivo no vacío de hasta 10 MB.',
        );
        return;
      }
      final saved = await widget.client.uploadAttachment(
        evaluationId: widget.evaluationId,
        itemId: widget.item.id,
        filename: file.name,
        description: detail,
        bytes: bytes,
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      description.clear();
      setState(() {
        files = [...files, saved];
        selectedFile = null;
        savedFilename = saved.filename;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => fileError = 'No se pudo guardar el archivo. Intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  Future<void> _delete(AttachmentRecord file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar evidencia'),
        content: Text('¿Eliminar ${file.filename}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await widget.client.deleteAttachment(
        widget.evaluationId,
        widget.item.id,
        file.id,
        widget.csrfToken,
      );
      if (mounted) await _load();
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo eliminar la evidencia.');
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !fileBusy,
    child: AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MonoLabel('Evidencias', color: AppTheme.green),
          const SizedBox(height: 6),
          Text('Archivos · ${widget.item.code}'),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: loading
            ? const LoadingView(message: 'Cargando archivos')
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          error!,
                          style: const TextStyle(color: AppTheme.danger),
                        ),
                      ),
                    if (widget.canEdit) ...[
                      TextButton.icon(
                        onPressed: fileBusy ? null : _selectFile,
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: Text(
                          selectedFile == null
                              ? 'Seleccionar archivo'
                              : 'Cambiar archivo',
                        ),
                      ),
                      if (selectedFile case final file?)
                        Text('Seleccionado: ${file.name}'),
                      TextField(
                        controller: description,
                        readOnly: uploading,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          labelText: 'Descripción de la evidencia *',
                          helperText:
                              'PDF, PNG, JPG, DOCX o XLSX. Máximo 10 MB.',
                          helperMaxLines: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (files.isEmpty)
                      const Text('No hay archivos adjuntos.')
                    else
                      for (final file in files)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.description_outlined,
                            size: 20,
                          ),
                          title: Text(file.filename),
                          subtitle: Text(
                            '${file.description.isEmpty ? 'Sin descripción' : file.description} · ${file.size} bytes',
                          ),
                          trailing: Wrap(
                            children: [
                              IconButton(
                                tooltip: 'Descargar evidencia',
                                icon: const Icon(
                                  Icons.download_outlined,
                                  size: 20,
                                ),
                                onPressed: () => launchUrl(
                                  widget.client.attachmentUrl(
                                    widget.evaluationId,
                                    widget.item.id,
                                    file.id,
                                  ),
                                ),
                              ),
                              if (widget.canEdit)
                                IconButton(
                                  tooltip: 'Eliminar evidencia',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: fileBusy
                                      ? null
                                      : () => _delete(file),
                                ),
                            ],
                          ),
                        ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enlaces de evidencia',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    for (final link in links)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(link.description),
                        subtitle: Text(link.url),
                        onTap: () => launchUrl(Uri.parse(link.url)),
                        trailing: widget.canEdit
                            ? IconButton(
                                tooltip: 'Eliminar enlace',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: fileBusy
                                    ? null
                                    : () => _deleteLink(link),
                              )
                            : null,
                      ),
                    if (widget.canEdit) ...[
                      TextField(
                        controller: linkUrl,
                        decoration: const InputDecoration(
                          labelText: 'Enlace HTTP(S) *',
                        ),
                      ),
                      TextField(
                        controller: linkDescription,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          labelText: 'Descripción del enlace *',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: fileBusy ? null : _addLink,
                        icon: const Icon(Icons.add_link),
                        label: const Text('Añadir enlace'),
                      ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if ((fileError ?? savedFilename) != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  fileError ?? 'Archivo guardado: $savedFilename',
                  style: TextStyle(
                    color: fileError != null ? AppTheme.danger : AppTheme.green,
                  ),
                ),
              ),
            OverflowBar(
              spacing: 8,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  onPressed: fileBusy ? null : () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
                if (widget.canEdit)
                  FilledButton(
                    onPressed: loading || fileBusy || selectedFile == null
                        ? null
                        : _upload,
                    child: Text(uploading ? 'Guardando…' : 'Guardar archivo'),
                  ),
              ],
            ),
          ],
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
    required this.improvementAction,
    required this.observedAt,
    this.contributorRole,
  });

  final String value;
  final String responsible;
  final String observation;
  final String? evidenceUrl;
  final String? naReason;
  final String improvementAction;
  final DateTime observedAt;
  final String? contributorRole;
}

class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog({
    required this.item,
    required this.current,
    this.selectedResult,
  });

  final ChecklistItemRecord item;
  final AnswerRecord? current;
  final String? selectedResult;

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  final key = GlobalKey<FormState>();
  late DateTime observedAt =
      widget.current?.observedAt.toLocal() ?? DateTime.now();
  late String? value = widget.selectedResult ?? widget.current?.value;
  String? contributorRole;
  late final responsible = TextEditingController(
    text: widget.current?.responsible ?? '',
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
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MonoLabel('Detalle de respuesta', color: AppTheme.green),
        const SizedBox(height: 6),
        Text('Responder ${widget.item.code}'),
      ],
    ),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.item.contributorRoles.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  key: const ValueKey('answer-contributor-role'),
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Rol que evalúa esta pregunta *',
                  ),
                  hint: const Text('Selecciona el rol que aporta'),
                  validator: (selected) => selected == null
                      ? 'Selecciona un rol antes de guardar.'
                      : null,
                  items: [
                    for (final role in widget.item.contributorRoles)
                      DropdownMenuItem(
                        value: role,
                        child: Text(
                          '$role · ${basicProfileRoles[role] ?? role}',
                        ),
                      ),
                  ],
                  onChanged: (selected) =>
                      setState(() => contributorRole = selected),
                ),
                const SizedBox(height: 10),
              ],
              DropdownButtonFormField<String>(
                initialValue: value,
                decoration: const InputDecoration(labelText: 'Resultado *'),
                hint: const Text('Selecciona un resultado'),
                validator: (selected) => selected == null
                    ? 'Selecciona un resultado antes de guardar.'
                    : null,
                isExpanded: true,
                items: [
                  for (final entry in evaluationParameters.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text('${entry.value.$1} (${entry.key})'),
                    ),
                ],
                onChanged: (selected) {
                  if (selected != null) setState(() => value = selected);
                },
              ),
              const SizedBox(height: 10),
              if (evaluationParameters[value] case final parameter?) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${parameter.$2}. ${widget.item.criteria[value] ?? parameter.$3}',
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Evidencia esperada: ${widget.item.expectedEvidence}',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: responsible,
                decoration: const InputDecoration(
                  labelText: 'Responsable de la práctica *',
                ),
                validator: (text) => text == null || text.trim().isEmpty
                    ? 'Escribe el responsable.'
                    : null,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    'Fecha: ${observedAt.toIso8601String().substring(0, 10)}',
                  ),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: observedAt,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (date != null && mounted) {
                      setState(() => observedAt = date);
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: observation,
                decoration: InputDecoration(
                  labelText: value == 'P' || value == 'NC'
                      ? 'Observación de la brecha *'
                      : 'Observación',
                ),
                validator: (text) =>
                    (value == 'P' || value == 'NC') &&
                        (text == null || text.trim().isEmpty)
                    ? 'Describe qué falta para cumplir la pregunta.'
                    : null,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: improvementAction,
                decoration: const InputDecoration(
                  labelText: 'Acción de mejora',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),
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
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Para adjuntar un archivo, guarda la respuesta y abre Archivos de evidencia.',
                ),
              ),
              if (value == 'NA') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: naReason,
                  decoration: const InputDecoration(
                    labelText: 'Motivo de no aplicación *',
                  ),
                  validator: (text) => text == null || text.trim().isEmpty
                      ? 'Explica por qué la pregunta no aplica.'
                      : null,
                ),
              ],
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
              value: value!,
              responsible: responsible.text.trim(),
              observation: observation.text.trim(),
              evidenceUrl: evidence.text.trim(),
              naReason: value == 'NA' ? naReason.text.trim() : null,
              improvementAction: improvementAction.text.trim(),
              observedAt: observedAt,
              contributorRole: contributorRole,
            ),
          );
        },
        child: const Text('Guardar respuesta'),
      ),
    ],
  );
}

class _EvaluationRubric extends StatelessWidget {
  const _EvaluationRubric();

  @override
  Widget build(BuildContext context) => ExpansionTile(
    leading: const Icon(Icons.rule_outlined),
    title: const Text('Parámetros de evaluación'),
    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final entry in evaluationParameters.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '${entry.key} · ${entry.value.$1} (${entry.value.$2}). ${entry.value.$3}',
          ),
        ),
      const Divider(),
      const Text(
        'Cumplimiento = (C + 0,5 × P) ÷ (total − NA) × 100. Las preguntas sin responder siguen pendientes y permanecen en el total.',
      ),
      const SizedBox(height: 8),
      const Text(
        'Puedes guardar «Cumple» y adjuntar la evidencia después. Para alcanzar el estado «Conforme», todos los ítems que cumplen deben tener evidencia.',
      ),
    ],
  );
}

class _MetricChip extends StatelessWidget {
  const _MetricChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppTheme.surface.withValues(alpha: .85),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppTheme.hairline),
    ),
    child: MonoLabel(label, color: AppTheme.body),
  );
}

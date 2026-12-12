import 'package:flutter/material.dart';

import '../dashboard/dashboard_page.dart';
import '../session/session_client.dart';
import 'evaluation_checklist_page.dart';
import 'evaluation_client.dart';

class EvaluationHomePage extends StatefulWidget {
  const EvaluationHomePage({
    required this.session,
    this.client,
    this.initialOrganizationId,
    this.onOrganizationSelected,
    this.partCodeToEvaluate,
    super.key,
  });

  final SessionData session;
  final EvaluationClient? client;
  final int? initialOrganizationId;
  final ValueChanged<int>? onOrganizationSelected;
  final String? partCodeToEvaluate;

  @override
  State<EvaluationHomePage> createState() => _EvaluationHomePageState();
}

class _EvaluationHomePageState extends State<EvaluationHomePage> {
  late final EvaluationClient client = widget.client ?? EvaluationClient();
  List<OrganizationRecord> organizations = const [];
  List<ReviewedChecklistRecord> checklists = const [];
  List<EvaluationRecord> evaluations = const [];
  int? selectedOrganization;
  bool loading = true;
  String? error;
  String checklistQuery = '';

  List<ReviewedChecklistRecord> get matchingChecklists => checklists
      .where(
        (list) => list.partCode.toLowerCase().contains(
          checklistQuery.trim().toLowerCase(),
        ),
      )
      .toList(growable: false);

  bool get canWrite =>
      widget.session.role == 'administrator' ||
      widget.session.role == 'evaluator';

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
      final responses = await Future.wait<Object>([
        client.organizations(),
        client.reviewedChecklists(),
      ]);
      final loadedOrganizations = responses[0] as List<OrganizationRecord>;
      final loadedChecklists = responses[1] as List<ReviewedChecklistRecord>;
      final preferred = widget.initialOrganizationId;
      final selected = loadedOrganizations.isEmpty
          ? null
          : loadedOrganizations.any((org) => org.id == preferred)
          ? preferred
          : loadedOrganizations.first.id;
      final loadedEvaluations = selected == null
          ? <EvaluationRecord>[]
          : await client.evaluations(selected);
      if (!mounted) return;
      setState(() {
        organizations = loadedOrganizations;
        checklists = loadedChecklists;
        evaluations = loadedEvaluations;
        selectedOrganization = selected;
        loading = false;
      });
      if (selected != null) widget.onOrganizationSelected?.call(selected);
      if (widget.partCodeToEvaluate != null) {
        await _openForPart(widget.partCodeToEvaluate!);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudieron cargar las evaluaciones. Reintenta.';
        });
      }
    }
  }

  Future<void> _selectOrganization(int id) async {
    widget.onOrganizationSelected?.call(id);
    setState(() {
      selectedOrganization = id;
      evaluations = const [];
      loading = true;
    });
    try {
      final loaded = await client.evaluations(id);
      if (mounted) {
        setState(() {
          evaluations = loaded;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo cargar el historial de la organización.';
        });
      }
    }
  }

  Future<void> _createOrganization() async {
    final draft = await showDialog<_OrganizationDraft>(
      context: context,
      builder: (_) => const _CreateOrganizationDialog(),
    );
    if (draft == null || !mounted) return;
    setState(() => loading = true);
    try {
      final created = await client.createOrganization(
        name: draft.name,
        peopleCount: draft.peopleCount,
        targetProfile: draft.profile,
        csrfToken: widget.session.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        organizations = [...organizations, created]
          ..sort((a, b) => a.name.compareTo(b.name));
        selectedOrganization = created.id;
        evaluations = const [];
        loading = false;
        error = null;
      });
      widget.onOrganizationSelected?.call(created.id);
      if (created.peopleCount > 25) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Esta organización supera el tamaño de una VSE (25 personas).',
            ),
          ),
        );
      }
      if (widget.partCodeToEvaluate != null && mounted) {
        await _openForPart(widget.partCodeToEvaluate!);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo crear la organización. Revisa los datos.';
        });
      }
    }
  }

  Future<void> _openEvaluation(EvaluationRecord evaluation) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EvaluationChecklistPage(
          evaluation: evaluation,
          session: widget.session,
          client: client,
        ),
      ),
    );
    if (mounted && selectedOrganization != null) {
      await _selectOrganization(selectedOrganization!);
    }
  }

  void _openDashboard() {
    final id = selectedOrganization;
    if (id == null) return;
    final organization = organizations.firstWhere((entry) => entry.id == id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DashboardPage(
          organizationId: id,
          organizationName: organization.name,
          client: client,
        ),
      ),
    );
  }

  Future<void> _startEvaluation(ReviewedChecklistRecord checklist) async {
    final organizationId = selectedOrganization;
    if (organizationId == null) return;
    final existing = _inProgressFor(checklist);
    if (existing != null) {
      await _openEvaluation(existing);
      return;
    }
    setState(() => loading = true);
    try {
      final evaluation = await client.startEvaluation(
        organizationId: organizationId,
        checklistVersionId: checklist.id,
        csrfToken: widget.session.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        evaluations = [evaluation, ...evaluations];
        loading = false;
        error = null;
      });
      await _openEvaluation(evaluation);
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo iniciar la evaluación.';
        });
      }
    }
  }

  EvaluationRecord? _inProgressFor(ReviewedChecklistRecord checklist) {
    for (final evaluation in evaluations) {
      if (evaluation.partCode == checklist.partCode &&
          evaluation.listVersion == checklist.version &&
          evaluation.status == 'in_progress') {
        return evaluation;
      }
    }
    return null;
  }

  Future<void> _openForPart(String partCode) async {
    if (selectedOrganization == null) {
      _showNotice('Primero registra una organización para evaluar esta norma.');
      return;
    }
    final current = checklists.where((list) => list.partCode == partCode);
    if (current.isEmpty) {
      _showNotice('No hay una lista disponible para esta norma.');
      return;
    }
    final checklist = current.first;
    for (final evaluation in evaluations) {
      if (evaluation.partCode == partCode &&
          evaluation.status == 'in_progress' &&
          evaluation.listVersion == checklist.version) {
        await _openEvaluation(evaluation);
        return;
      }
    }
    if (canWrite) {
      await _startEvaluation(checklist);
      return;
    }
    _showNotice('Tu cuenta permite consultar evaluaciones existentes.');
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Evaluaciones')),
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
              constraints: const BoxConstraints(maxWidth: 1050),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tu espacio de evaluación',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '1. Elige una organización  ·  2. Inicia una lista  ·  3. Revisa tus resultados',
                          style: TextStyle(color: Colors.white, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Organización',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (organizations.isEmpty)
                    const Text('Todavía no hay organizaciones registradas.')
                  else
                    DropdownButtonFormField<int>(
                      key: ValueKey(selectedOrganization),
                      initialValue: selectedOrganization,
                      decoration: const InputDecoration(
                        labelText: 'Organización activa',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final org in organizations)
                          DropdownMenuItem(
                            value: org.id,
                            child: Text(org.name),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) {
                          _selectOrganization(id);
                        }
                      },
                    ),
                  if (selectedOrganization != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _openDashboard,
                        icon: const Icon(Icons.bar_chart),
                        label: const Text('Ver tablero'),
                      ),
                    ),
                  ],
                  if (canWrite) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _createOrganization,
                        icon: const Icon(Icons.add),
                        label: const Text('Nueva organización'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Evaluaciones guardadas',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (evaluations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Esta organización aún no tiene evaluaciones.',
                      ),
                    )
                  else
                    for (final evaluation in evaluations)
                      Card(
                        margin: const EdgeInsets.only(top: 8),
                        child: ListTile(
                          leading: Icon(
                            evaluation.status == 'finalized'
                                ? Icons.task_alt
                                : Icons.pending_actions_outlined,
                          ),
                          title: Text('ISO/IEC ${evaluation.partCode}'),
                          subtitle: Text(
                            '${evaluation.createdAt.toLocal().toString().substring(0, 16)} '
                            '· ${evaluation.status == 'finalized' ? 'Finalizada' : 'En curso'}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openEvaluation(evaluation),
                        ),
                      ),
                  const SizedBox(height: 24),
                  Text(
                    'Listas disponibles',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Busca una parte y selecciona Iniciar para comenzar.',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Buscar una norma',
                      hintText: 'Por ejemplo, 5-1-2',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) =>
                        setState(() => checklistQuery = value),
                  ),
                  if (checklists.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Aún no hay listas disponibles. Solicita al administrador '
                        'que cargue o prepare una versión preliminar.',
                      ),
                    )
                  else if (matchingChecklists.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text('No encontramos una lista con ese código.'),
                    )
                  else
                    for (final checklist in matchingChecklists)
                      Card(
                        margin: const EdgeInsets.only(top: 8),
                        child: ListTile(
                          leading: const Icon(Icons.fact_check_outlined),
                          title: Text('ISO/IEC ${checklist.partCode}'),
                          subtitle: Text(_checklistDescription(checklist)),
                          trailing: canWrite && selectedOrganization != null
                              ? TextButton(
                                  onPressed: () => _startEvaluation(checklist),
                                  child: Text(
                                    _inProgressFor(checklist) == null
                                        ? 'Iniciar'
                                        : 'Continuar',
                                  ),
                                )
                              : null,
                        ),
                      ),
                ],
              ),
            ),
          ),
  );

  String _checklistDescription(ReviewedChecklistRecord checklist) {
    final version = checklist.version;
    final review = version.contains('parcial')
        ? 'parcial; cobertura incompleta'
        : version.contains('preliminar')
        ? 'preliminar; cobertura pendiente'
        : 'revisión interna; no confirma exhaustividad';
    return '${checklist.itemCount} preguntas · $review';
  }
}

class _OrganizationDraft {
  const _OrganizationDraft(this.name, this.peopleCount, this.profile);

  final String name;
  final int peopleCount;
  final String profile;
}

class _CreateOrganizationDialog extends StatefulWidget {
  const _CreateOrganizationDialog();

  @override
  State<_CreateOrganizationDialog> createState() =>
      _CreateOrganizationDialogState();
}

class _CreateOrganizationDialogState extends State<_CreateOrganizationDialog> {
  final key = GlobalKey<FormState>();
  final name = TextEditingController();
  final people = TextEditingController();
  String? profile;

  @override
  void dispose() {
    name.dispose();
    people.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nueva organización'),
    content: Form(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Escribe un nombre.'
                : null,
          ),
          TextFormField(
            controller: people,
            decoration: const InputDecoration(labelText: 'Número de personas'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            validator: (value) {
              final count = int.tryParse(value ?? '');
              return count == null || count < 1
                  ? 'Escribe un número mayor que cero.'
                  : null;
            },
          ),
          if ((int.tryParse(people.text) ?? 0) > 25)
            const Text(
              'Esta organización supera el tamaño de una VSE (25 personas).',
            ),
          DropdownButtonFormField<String>(
            initialValue: profile,
            decoration: const InputDecoration(labelText: 'Perfil objetivo'),
            items: const [
              DropdownMenuItem(value: 'Entrada', child: Text('Entrada')),
              DropdownMenuItem(value: 'Básico', child: Text('Básico')),
              DropdownMenuItem(value: 'Intermedio', child: Text('Intermedio')),
              DropdownMenuItem(value: 'Avanzado', child: Text('Avanzado')),
            ],
            onChanged: (value) => setState(() => profile = value),
            validator: (value) => value == null ? 'Elige un perfil.' : null,
          ),
        ],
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
            _OrganizationDraft(
              name.text.trim(),
              int.parse(people.text),
              profile!,
            ),
          );
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}

import 'package:flutter/material.dart';

import '../dashboard/dashboard_page.dart';
import '../design/app_theme.dart';
import '../design/ui.dart';
import '../session/session_client.dart';
import 'evaluation_checklist_page.dart';
import 'evaluation_client.dart';
import 'work_statement_page.dart';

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
        evaluations = [
          evaluation,
          ...evaluations.where((value) => value.id != evaluation.id),
        ];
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
    final sharedBasicDraft =
        checklist.partCode == '29110-5-1-2' &&
        organizations.any(
          (org) => org.id == selectedOrganization && org.managedTeam,
        );
    for (final evaluation in evaluations) {
      if (evaluation.partCode == checklist.partCode &&
          (sharedBasicDraft || evaluation.listVersion == checklist.version) &&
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
    if (!canWrite) {
      final published = evaluations
          .where(
            (value) =>
                value.partCode == partCode && value.status == 'finalized',
          )
          .firstOrNull;
      if (published != null) {
        await _openEvaluation(published);
      } else {
        _showNotice('Todavía no hay evaluaciones finalizadas para esta norma.');
      }
      return;
    }
    final current = checklists.where((list) => list.partCode == partCode);
    if (current.isEmpty) {
      _showNotice('No hay una lista disponible para esta norma.');
      return;
    }
    await _startEvaluation(current.first);
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _checklistDescription(ReviewedChecklistRecord checklist) {
    final version = checklist.version;
    final review = version.contains('parcial')
        ? 'parcial; cobertura incompleta'
        : version.contains('preliminar')
        ? 'preliminar; cobertura pendiente'
        : 'revisión interna; no confirma exhaustividad';
    return '${checklist.itemCount} preguntas · $review';
  }

  String _dateLabel(DateTime value) {
    final local = value.toLocal();
    final iso = local.toIso8601String();
    return iso.length >= 16
        ? iso.substring(0, 16).replaceFirst('T', ' · ')
        : iso;
  }

  Widget _hero() => Container(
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
          right: -50,
          top: -70,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.gold.withValues(alpha: .16),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MonoLabel('Espacio de evaluación', color: AppTheme.green),
              const SizedBox(height: 6),
              const Text(
                'Tu espacio de evaluación',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final step in const [
                    '01 · Elige una organización',
                    '02 · Inicia una lista',
                    '03 · Revisa tus resultados',
                  ])
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surface.withValues(alpha: .85),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppTheme.hairline),
                      ),
                      child: MonoLabel(step, color: AppTheme.body),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _kpiStrip() => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: KpiTile(
            label: 'Organizaciones',
            value: '${organizations.length}',
            caption: organizations.isEmpty ? 'Sin registrar' : 'Disponibles',
            icon: Icons.apartment_rounded,
            accent: organizations.isNotEmpty,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: KpiTile(
            label: 'Partes disponibles',
            value: '${checklists.map((list) => list.partCode).toSet().length}',
            caption: 'Catálogo evaluable',
            icon: Icons.checklist_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: KpiTile(
            label: 'Evaluaciones',
            value: '${evaluations.length}',
            caption: 'Organización activa',
            icon: Icons.insights_rounded,
            accent: evaluations.isNotEmpty,
          ),
        ),
      ],
    ),
  );

  Widget _workspaceBar() {
    final dropdown = organizations.isEmpty
        ? const Text('Todavía no hay organizaciones registradas.')
        : DropdownButtonFormField<int>(
            key: ValueKey(selectedOrganization),
            initialValue: selectedOrganization,
            decoration: const InputDecoration(labelText: 'Organización activa'),
            items: [
              for (final org in organizations)
                DropdownMenuItem(value: org.id, child: Text(org.name)),
            ],
            onChanged: (id) {
              if (id != null) {
                _selectOrganization(id);
              }
            },
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final selector = SurfacePanel(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MonoLabel('Organización', color: AppTheme.green),
              const SizedBox(height: 7),
              dropdown,
            ],
          ),
        );
        final actions = SurfacePanel(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MonoLabel('Acciones', color: AppTheme.green),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (selectedOrganization != null)
                    OutlinedButton.icon(
                      onPressed: _openDashboard,
                      icon: const Icon(Icons.bar_chart, size: 18),
                      label: const Text('Ver tablero'),
                    ),
                  if (selectedOrganization != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.description_outlined, size: 18),
                      label: const Text('Enunciado del trabajo'),
                      onPressed: () {
                        final org = organizations.firstWhere(
                          (org) => org.id == selectedOrganization,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WorkStatementPage(
                              organizationId: org.id,
                              organizationName: org.name,
                              csrfToken: widget.session.csrfToken,
                            ),
                          ),
                        );
                      },
                    ),
                  if (canWrite)
                    OutlinedButton.icon(
                      onPressed: _createOrganization,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nueva organización'),
                    ),
                ],
              ),
            ],
          ),
        );
        if (constraints.maxWidth < 700) {
          return Column(
            children: [selector, const SizedBox(height: 12), actions],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: selector),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: actions),
            ],
          ),
        );
      },
    );
  }

  Widget _evaluationsSection() {
    final Widget body;
    if (evaluations.isEmpty) {
      body = SurfacePanel(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Text(
          'Esta organización aún no tiene evaluaciones.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    } else {
      body = TechTable(
        head: [
          const Expanded(flex: 40, child: ColumnLabel('Parte')),
          const SizedBox(width: 92, child: ColumnLabel('Estado')),
          const Expanded(flex: 34, child: ColumnLabel('Creada')),
          const SizedBox(width: 20, child: ColumnLabel('')),
        ],
        rows: [
          for (final evaluation in evaluations)
            TableRowShell(
              onTap: () => _openEvaluation(evaluation),
              child: Row(
                children: [
                  Expanded(
                    flex: 40,
                    child: Text(
                      'ISO/IEC ${evaluation.partCode}',
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: StatusTag(
                      evaluation.status == 'finalized'
                          ? 'Finalizada'
                          : 'En curso',
                      tone: evaluation.status == 'finalized'
                          ? TagTone.ok
                          : TagTone.warn,
                    ),
                  ),
                  Expanded(
                    flex: 34,
                    child: Text(
                      '${_dateLabel(evaluation.createdAt)}\n'
                      '${evaluation.scorePercent == null ? 'Sin porcentaje' : '${evaluation.scorePercent!.toStringAsFixed(1)} %'}'
                      '${evaluation.evaluator.isEmpty ? '' : ' · ${evaluation.evaluator}'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(
                    width: 20,
                    child: Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Evaluaciones guardadas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            StatusTag('${evaluations.length}'),
          ],
        ),
        const SizedBox(height: 10),
        body,
      ],
    );
  }

  Widget _listsSection() {
    final Widget body;
    if (checklists.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Aún no hay listas disponibles. Solicita al administrador que cargue '
          'o prepare una versión preliminar.',
        ),
      );
    } else if (matchingChecklists.isEmpty) {
      body = const EmptyState(
        icon: Icons.search_off,
        title: 'No encontramos una lista con ese código.',
        message: 'Prueba con otro código de parte normativa.',
      );
    } else {
      body = TechTable(
        head: [
          const Expanded(flex: 30, child: ColumnLabel('Parte')),
          const Expanded(flex: 52, child: ColumnLabel('Contenido')),
          const SizedBox(width: 90, child: ColumnLabel('')),
        ],
        rows: [
          for (final checklist in matchingChecklists)
            TableRowShell(
              child: Row(
                children: [
                  Expanded(
                    flex: 30,
                    child: Text(
                      'ISO/IEC ${checklist.partCode}',
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 52,
                    child: Text(
                      _checklistDescription(checklist),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  SizedBox(
                    width: 90,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: canWrite && selectedOrganization != null
                          ? TextButton(
                              onPressed: () => _startEvaluation(checklist),
                              child: Text(
                                _inProgressFor(checklist) == null
                                    ? 'Iniciar'
                                    : 'Continuar',
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Listas disponibles',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            StatusTag('${matchingChecklists.length}'),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'Elige la parte que deseas evaluar. Cada parte tiene una lista disponible.',
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Buscar una norma',
            hintText: 'Por ejemplo, 5-1-2',
            prefixIcon: Icon(Icons.search, size: 20),
            isDense: true,
          ),
          onChanged: (value) => setState(() => checklistQuery = value),
        ),
        const SizedBox(height: 8),
        body,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (loading) {
      child = const LoadingView(message: 'Cargando evaluaciones');
    } else if (error != null) {
      child = ErrorView(message: error!, onRetry: _load);
    } else {
      child = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(),
                  const SizedBox(height: 8),
                  _workspaceBar(),
                  const SizedBox(height: 10),
                  _listsSection(),
                  const SizedBox(height: 20),
                  _kpiStrip(),
                  const SizedBox(height: 16),
                  _evaluationsSection(),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: techAppBar(
        context,
        title: 'Evaluaciones',
        kicker: 'Autoevaluación ISO/IEC 29110',
      ),
      body: child,
    );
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
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonoLabel('Entidad muy pequeña · VSE', color: AppTheme.green),
        SizedBox(height: 6),
        Text('Nueva organización'),
      ],
    ),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la organización',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Escribe un nombre.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: people,
                decoration: const InputDecoration(
                  labelText: 'Número de personas',
                ),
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
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Esta organización supera el tamaño de una VSE (25 personas).',
                    style: TextStyle(color: AppTheme.warn, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: profile,
                decoration: const InputDecoration(labelText: 'Perfil objetivo'),
                items: const [
                  DropdownMenuItem(value: 'Entrada', child: Text('Entrada')),
                  DropdownMenuItem(value: 'Básico', child: Text('Básico')),
                  DropdownMenuItem(
                    value: 'Intermedio',
                    child: Text('Intermedio'),
                  ),
                  DropdownMenuItem(value: 'Avanzado', child: Text('Avanzado')),
                ],
                onChanged: (value) => setState(() => profile = value),
                validator: (value) => value == null ? 'Elige un perfil.' : null,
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

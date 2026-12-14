import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
import 'catalog.dart';
import 'catalog_part_page.dart';
import 'family_map_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({
    required this.catalog,
    this.onLogout,
    this.onEvaluations,
    this.onEvaluatePart,
    this.onAdministration,
    this.onLogin,
    this.sessionName,
    this.sessionRole,
    super.key,
  });

  final Catalog catalog;
  final VoidCallback? onLogout;
  final VoidCallback? onEvaluations;
  final ValueChanged<String>? onEvaluatePart;
  final VoidCallback? onAdministration;
  final VoidCallback? onLogin;
  final String? sessionName;
  final String? sessionRole;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String query = '';
  String? selectedGroup;
  String? previewCode;
  final searchController = TextEditingController();

  void _clearSearch() {
    searchController.clear();
    setState(() => query = '');
  }

  void _resetFilters() {
    searchController.clear();
    setState(() {
      query = '';
      selectedGroup = null;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _openMap() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FamilyMapPage(
        catalog: widget.catalog,
        onEvaluatePart: widget.onEvaluatePart,
      ),
    ),
  );

  void _openPart(CatalogPart part) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          CatalogPartPage(part: part, onEvaluatePart: widget.onEvaluatePart),
    ),
  );

  List<Widget> _appBarActions(double width) {
    final compact = width < 480;
    return [
      if (widget.onLogin != null)
        if (width < 600)
          IconButton(
            tooltip: 'Iniciar sesión',
            onPressed: widget.onLogin,
            icon: const Icon(Icons.login),
          )
        else
          TextButton.icon(
            onPressed: widget.onLogin,
            icon: const Icon(Icons.login),
            label: const Text('Iniciar sesión'),
          ),
      if (widget.onAdministration != null)
        IconButton(
          tooltip: 'Administración',
          icon: const Icon(Icons.manage_accounts_outlined),
          onPressed: widget.onAdministration,
        ),
      if (widget.onEvaluations != null)
        if (!compact && width >= 1000)
          Tooltip(
            message: 'Evaluaciones',
            child: TextButton.icon(
              onPressed: widget.onEvaluations,
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('Evaluaciones'),
            ),
          )
        else if (!compact)
          IconButton(
            tooltip: 'Evaluaciones',
            icon: const Icon(Icons.assignment_outlined),
            onPressed: widget.onEvaluations,
          ),
      if (!compact)
        if (width >= 1000)
          Tooltip(
            message: 'Mapa de la familia',
            child: TextButton.icon(
              onPressed: _openMap,
              icon: const Icon(Icons.account_tree_outlined),
              label: const Text('Mapa de la familia'),
            ),
          )
        else
          IconButton(
            tooltip: 'Mapa de la familia',
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: _openMap,
          ),
      if (widget.onLogout != null)
        IconButton(
          tooltip: 'Cerrar sesión',
          icon: const Icon(Icons.logout),
          onPressed: widget.onLogout,
        ),
    ];
  }

  Widget _heroCell({required Widget child}) =>
      Padding(padding: const EdgeInsets.fromLTRB(26, 28, 26, 28), child: child);

  Widget _hero({
    required bool narrow,
    required bool compact,
    required int groups,
    required int freeCount,
  }) {
    final first = _heroCell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const MonoLabel('Archivo técnico · VSE', color: AppTheme.green),
          const SizedBox(height: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Guía ISO/IEC',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                '29110',
                style: TextStyle(
                  color: AppTheme.greenDark,
                  fontSize: compact ? 46 : 58,
                  fontWeight: FontWeight.w800,
                  height: .98,
                  letterSpacing: -2.6,
                ),
              ),
              const SizedBox(height: 12),
              Container(height: 1, color: AppTheme.hairline),
              const SizedBox(height: 10),
              const Text(
                'Perfiles de ciclo de vida para entidades muy pequeñas',
                style: TextStyle(
                  color: AppTheme.body,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final second = _heroCell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Biblioteca digital navegable, listas de verificación y tablero de '
            'cumplimiento normativo en una sola interfaz.',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: compact ? 15 : 16.5,
              fontWeight: FontWeight.w500,
              height: 1.45,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroStat('${widget.catalog.parts.length}', 'partes'),
              _HeroStat('$groups', 'grupos'),
              _HeroStat('$freeCount', 'acceso libre'),
            ],
          ),
        ],
      ),
    );

    final third = _heroCell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const MonoLabel('Sesión', color: AppTheme.green),
          const SizedBox(height: 8),
          Text(
            widget.onLogout != null ? 'Sesión activa' : 'Biblioteca pública',
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.sessionName == null
                ? 'Explora el catálogo o inicia sesión para guardar evaluaciones.'
                : '${widget.sessionName} · ${switch (widget.sessionRole) {
                    'administrator' => 'Administrador',
                    'evaluator' => 'Evaluador',
                    'consultant' => 'Consultor',
                    _ => 'Usuario',
                  }}',
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _openMap,
                icon: const Icon(Icons.account_tree_outlined, size: 18),
                label: const Text('Ver mapa'),
              ),
              if (widget.onEvaluations != null)
                OutlinedButton.icon(
                  onPressed: widget.onEvaluations,
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(
                    widget.sessionRole == 'consultant'
                        ? 'Consultar evaluaciones'
                        : 'Evaluaciones',
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final cells = [first, second, third];
    final content = narrow
        ? Column(
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) const TechRule(),
                cells[i],
              ],
            ],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cells.length; i++) ...[
                  if (i > 0) Container(width: 1, color: AppTheme.hairline),
                  Expanded(child: cells[i]),
                ],
              ],
            ),
          );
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
            right: -50,
            top: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.gold.withValues(alpha: .18),
              ),
            ),
          ),
          Positioned(
            left: -60,
            bottom: -90,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.green.withValues(alpha: .10),
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }

  Widget _filterTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Material(
      color: selected ? AppTheme.green : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.body,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _filterBar(
    BuildContext context,
    Map<String, int> groupCounts,
    int shownCount,
  ) => Container(
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.hairline),
      boxShadow: AppTheme.softShadow,
    ),
    padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
    child: Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterTab(
                label: 'Todas las categorías',
                selected: selectedGroup == null,
                onTap: () => setState(() => selectedGroup = null),
              ),
              for (final group in groupCounts.entries)
                _filterTab(
                  label: '${group.key} · ${group.value}',
                  selected: selectedGroup == group.key,
                  onTap: () => setState(() => selectedGroup = group.key),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar una parte de la norma',
                    labelText: 'Buscar por código, título o ficha',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close, size: 18),
                          ),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
              ),
              const SizedBox(width: 12),
              MonoLabel('$shownCount / ${widget.catalog.parts.length}'),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _statusTag(CatalogPart part) {
    final pending = part.details?.reviewStatus != CatalogReviewStatus.approved;
    if (pending) return const StatusTag('En revisión', tone: TagTone.warn);
    return switch (part.details!.access) {
      CatalogAccess.free => const StatusTag('Libre', tone: TagTone.ok),
      CatalogAccess.paid => const StatusTag('De pago', tone: TagTone.neutral),
      CatalogAccess.institutional => const StatusTag(
        'Institucional',
        tone: TagTone.accent,
      ),
    };
  }

  Widget _desktopLibrary(List<CatalogPart> parts) {
    final selected =
        parts.where((part) => part.code == previewCode).firstOrNull ??
        parts.first;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: TechTable(
              head: [
                const SizedBox(width: 32, child: ColumnLabel('#')),
                const Expanded(flex: 24, child: ColumnLabel('Código')),
                const Expanded(flex: 40, child: ColumnLabel('Título')),
                const Expanded(flex: 22, child: ColumnLabel('Grupo')),
                const SizedBox(width: 104, child: ColumnLabel('Acceso')),
                const SizedBox(width: 22, child: ColumnLabel('')),
              ],
              rows: [
                for (var i = 0; i < parts.length; i++)
                  TableRowShell(
                    selected: parts[i].code == selected.code,
                    onTap: () => setState(() => previewCode = parts[i].code),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            (i + 1).toString().padLeft(2, '0'),
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 24,
                          child: Text(
                            parts[i].code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.greenDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 40,
                          child: Text(
                            parts[i].title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Expanded(
                          flex: 22,
                          child: Text(
                            parts[i].group,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        SizedBox(width: 104, child: _statusTag(parts[i])),
                        SizedBox(
                          width: 22,
                          child: Icon(
                            parts[i].code == selected.code
                                ? Icons.visibility_outlined
                                : Icons.chevron_right,
                            size: 18,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(flex: 5, child: _preview(selected)),
        ],
      ),
    );
  }

  Widget _preview(CatalogPart selected) {
    final details = selected.details;
    return SurfacePanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.raised,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: const Row(
              children: [
                MonoLabel('Vista previa', color: AppTheme.body),
                Spacer(),
                Icon(Icons.north_east, size: 15, color: AppTheme.muted),
              ],
            ),
          ),
          const TechRule(),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              key: ValueKey(selected.code),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selected.displayCode,
                  style: const TextStyle(
                    color: AppTheme.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  selected.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Categoría: ${selected.group}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                const TechRule(),
                const SizedBox(height: 14),
                Text(
                  details?.purpose ??
                      'Consulta la ficha para conocer el estado de esta parte.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (details != null) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Edición: ${details.edition}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Acceso: ${switch (details.access) {
                          CatalogAccess.free => 'gratuito',
                          CatalogAccess.paid => 'de pago',
                          CatalogAccess.institutional => 'institucional',
                        }}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openPart(selected),
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Abrir ficha'),
                    ),
                    if (widget.onEvaluatePart != null)
                      OutlinedButton.icon(
                        onPressed: () => widget.onEvaluatePart!(selected.code),
                        icon: const Icon(Icons.fact_check_outlined, size: 18),
                        label: const Text('Evaluar'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileGroup(String heading, List<CatalogPart> parts) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                heading,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            StatusTag('${parts.length}'),
          ],
        ),
        const SizedBox(height: 10),
        TechTable(
          head: [
            const SizedBox(width: 28, child: ColumnLabel('#')),
            const Expanded(flex: 26, child: ColumnLabel('Código')),
            const Expanded(flex: 48, child: ColumnLabel('Título')),
            const SizedBox(width: 100, child: ColumnLabel('Acceso')),
            const SizedBox(width: 18, child: ColumnLabel('')),
          ],
          rows: [
            for (var i = 0; i < parts.length; i++)
              TableRowShell(
                onTap: () => _openPart(parts[i]),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 26,
                      child: Text(
                        parts[i].code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.greenDark,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 48,
                      child: Text(
                        parts[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 100, child: _statusTag(parts[i])),
                    const SizedBox(
                      width: 18,
                      child: Icon(
                        Icons.chevron_right,
                        size: 17,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shown = widget.catalog
        .search(query)
        .where((part) => selectedGroup == null || part.group == selectedGroup)
        .toList(growable: false);
    final groupCounts = <String, int>{};
    for (final part in widget.catalog.parts) {
      groupCounts.update(part.group, (count) => count + 1, ifAbsent: () => 1);
    }
    final groups = <String, List<CatalogPart>>{};
    for (final part in shown) {
      final heading = part.familyName == 'ISO/IEC 29110'
          ? part.group
          : '${part.familyName} · ${part.group}';
      groups.putIfAbsent(heading, () => []).add(part);
    }
    final freeCount = widget.catalog.parts
        .where((part) => part.details?.access == CatalogAccess.free)
        .length;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: techAppBar(
        context,
        title: 'Guía ISO/IEC 29110',
        kicker: 'Archivo técnico · VSE',
        actions: _appBarActions(width),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 760;
          final compact = constraints.maxHeight < 700;
          final side = narrow ? 16.0 : 32.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, 18, side, 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kPageMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(
                      narrow: constraints.maxWidth < 1020,
                      compact: compact,
                      groups: groupCounts.length,
                      freeCount: freeCount,
                    ),
                    SizedBox(height: compact ? 18 : 26),
                    _filterBar(context, groupCounts, shown.length),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Índice de la familia',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        MonoLabel(
                          '${shown.length} de ${widget.catalog.parts.length} partes',
                          color: AppTheme.body,
                          upper: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (groups.isEmpty)
                      EmptyState(
                        icon: Icons.search_off,
                        title: 'No se encontraron partes.',
                        message:
                            'Prueba con otro código o término de búsqueda.',
                        action: query.isNotEmpty || selectedGroup != null
                            ? TextButton.icon(
                                onPressed: _resetFilters,
                                icon: const Icon(
                                  Icons.library_books_outlined,
                                  size: 18,
                                ),
                                label: const Text('Mostrar todas las partes'),
                              )
                            : null,
                      )
                    else if (constraints.maxWidth >= 1000)
                      _desktopLibrary(shown)
                    else
                      for (final entry in groups.entries)
                        _mobileGroup(entry.key, entry.value),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppTheme.surface.withValues(alpha: .85),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTheme.hairline),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.greenDark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(width: 8),
        MonoLabel(label, color: AppTheme.muted),
      ],
    ),
  );
}

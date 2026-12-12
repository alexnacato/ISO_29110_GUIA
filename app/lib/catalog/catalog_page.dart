import 'package:flutter/material.dart';

import '../design/app_theme.dart';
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
    super.key,
  });

  final Catalog catalog;
  final VoidCallback? onLogout;
  final VoidCallback? onEvaluations;
  final ValueChanged<String>? onEvaluatePart;
  final VoidCallback? onAdministration;
  final VoidCallback? onLogin;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String query = '';
  String? selectedGroup;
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

  Widget _hero(bool narrow, bool compact) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(
      compact
          ? 20
          : narrow
          ? 26
          : 38,
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(
        colors: [Color(0xFF084D29), AppTheme.navy],
      ),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 24,
      runSpacing: 26,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 630),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BIBLIOTECA DIGITAL',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                ),
              ),
              SizedBox(height: compact ? 7 : 12),
              Text(
                'Explora la familia ISO/IEC 29110',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact
                      ? 24
                      : narrow
                      ? 27
                      : 34,
                  fontWeight: FontWeight.w700,
                  height: 1.18,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 12),
                Text(
                  'Encuentra cada parte, revisa su fuente y continúa con una evaluación documentada.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .86),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
              SizedBox(height: compact ? 14 : 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: _openMap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.gold,
                      foregroundColor: AppTheme.ink,
                    ),
                    icon: const Icon(Icons.account_tree_outlined),
                    label: const Text('Ver mapa'),
                  ),
                  if (widget.onEvaluations != null)
                    OutlinedButton.icon(
                      onPressed: widget.onEvaluations,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Mis evaluaciones'),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (!narrow && !compact)
          Container(
            width: 156,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.catalog.parts.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'partes disponibles',
                  style: TextStyle(color: Colors.white, height: 1.35),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _partCard(CatalogPart part, double width) {
    final access = part.details?.access;
    final pending = part.details?.reviewStatus != CatalogReviewStatus.approved;
    final status = pending
        ? 'En revisión'
        : switch (access!) {
            CatalogAccess.free => 'Acceso libre',
            CatalogAccess.paid => 'De pago',
            CatalogAccess.institutional => 'Institucional',
          };
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openPart(part),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        part.displayCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .4,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_outward,
                      color: AppTheme.teal,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  part.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Grupo: ${part.group}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: pending
                        ? const Color(0xFFFFF5E6)
                        : const Color(0xFFEAF4EA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: pending ? const Color(0xFF855D1C) : AppTheme.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guía ISO/IEC 29110'),
        actions: [
          if (widget.onLogin != null && MediaQuery.sizeOf(context).width < 600)
            IconButton(
              tooltip: 'Iniciar sesión',
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login),
            )
          else if (widget.onLogin != null)
            TextButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Ingresar'),
            ),
          if (widget.onAdministration != null)
            IconButton(
              tooltip: 'Administración',
              icon: const Icon(Icons.manage_accounts_outlined),
              onPressed: widget.onAdministration,
            ),
          if (widget.onEvaluations != null)
            IconButton(
              tooltip: 'Evaluaciones',
              icon: const Icon(Icons.assignment_outlined),
              onPressed: widget.onEvaluations,
            ),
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
          const SizedBox(width: 10),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 760;
          final compact = constraints.maxHeight < 700;
          final side = narrow ? 18.0 : 32.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, 12, side, 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(narrow, compact),
                    SizedBox(height: compact ? 18 : 30),
                    Text(
                      'Explorar normas',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Busca por código, título o contenido de la ficha.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Buscar una parte de la norma',
                        labelText: 'Buscar por código, título o ficha',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpiar búsqueda',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close),
                              ),
                      ),
                      onChanged: (value) => setState(() => query = value),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Filtrar por categoría',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('Todas las categorías'),
                              selected: selectedGroup == null,
                              onSelected: (_) =>
                                  setState(() => selectedGroup = null),
                            ),
                          ),
                          for (final group in groupCounts.entries)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text('${group.key} · ${group.value}'),
                                selected: selectedGroup == group.key,
                                onSelected: (_) =>
                                    setState(() => selectedGroup = group.key),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${shown.length} de ${widget.catalog.parts.length} partes',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (groups.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 44),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off,
                                color: AppTheme.teal,
                                size: 44,
                              ),
                              const SizedBox(height: 14),
                              const Text('No se encontraron partes.'),
                              const SizedBox(height: 5),
                              Text(
                                'Prueba con otro código o término.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (query.isNotEmpty || selectedGroup != null)
                                TextButton.icon(
                                  onPressed: _resetFilters,
                                  icon: const Icon(
                                    Icons.library_books_outlined,
                                  ),
                                  label: const Text('Mostrar todas las partes'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    for (final entry in groups.entries) ...[
                      const SizedBox(height: 27),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${entry.value.length}',
                            style: const TextStyle(
                              color: AppTheme.teal,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, box) {
                          final columns = box.maxWidth >= 1000
                              ? 3
                              : box.maxWidth >= 620
                              ? 2
                              : 1;
                          final cardWidth =
                              (box.maxWidth - (columns - 1) * 14) / columns;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              for (final part in entry.value)
                                _partCard(part, cardWidth),
                            ],
                          );
                        },
                      ),
                    ],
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

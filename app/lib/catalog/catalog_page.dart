import 'package:flutter/material.dart';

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
    super.key,
  });

  final Catalog catalog;
  final VoidCallback? onLogout;
  final VoidCallback? onEvaluations;
  final ValueChanged<String>? onEvaluatePart;
  final VoidCallback? onAdministration;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<CatalogPart>>{};
    for (final part in widget.catalog.search(query)) {
      final heading = part.familyName == 'ISO/IEC 29110'
          ? part.group
          : '${part.familyName} · ${part.group}';
      groups.putIfAbsent(heading, () => []).add(part);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guía ISO/IEC 29110'),
        actions: [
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
          if (widget.onLogout != null)
            IconButton(
              tooltip: 'Cerrar sesión',
              icon: const Icon(Icons.logout),
              onPressed: widget.onLogout,
            ),
          IconButton(
            tooltip: 'Mapa de la familia',
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FamilyMapPage(
                  catalog: widget.catalog,
                  onEvaluatePart: widget.onEvaluatePart,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por código, título o ficha',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: groups.isEmpty
                  ? const Center(child: Text('No se encontraron partes.'))
                  : ListView(
                      children: [
                        for (final entry in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 4),
                            child: Text(
                              entry.key,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          for (final part in entry.value)
                            Card(
                              child: ListTile(
                                title: Text(part.title),
                                subtitle: Text(part.displayCode),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CatalogPartPage(
                                      part: part,
                                      onEvaluatePart: widget.onEvaluatePart,
                                    ),
                                  ),
                                ),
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
}

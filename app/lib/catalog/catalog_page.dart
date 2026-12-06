import 'package:flutter/material.dart';

import 'catalog.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({required this.catalog, super.key});

  final Catalog catalog;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<CatalogPart>>{};
    for (final part in widget.catalog.search(query)) {
      groups.putIfAbsent(part.group, () => []).add(part);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Guía ISO/IEC 29110')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por código o título',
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
                                subtitle: Text('ISO/IEC ${part.code}'),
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

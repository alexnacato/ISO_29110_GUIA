import 'package:flutter/material.dart';

import 'catalog.dart';
import 'catalog_part_page.dart';

class FamilyMapPage extends StatelessWidget {
  const FamilyMapPage({required this.catalog, this.onEvaluatePart, super.key});

  final Catalog catalog;
  final ValueChanged<String>? onEvaluatePart;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<CatalogPart>>{};
    for (final part in catalog.parts) {
      final heading = part.familyName == 'ISO/IEC 29110'
          ? part.group
          : '${part.familyName} · ${part.group}';
      groups.putIfAbsent(heading, () => []).add(part);
    }
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = viewportWidth < 380 ? viewportWidth - 32 : 340.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de la familia')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  catalog.parts
                      .map((part) => part.familyName)
                      .toSet()
                      .join(' / '),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.arrow_downward, semanticLabel: 'Se divide en'),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final group in groups.entries)
                  SizedBox(
                    width: cardWidth,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.key,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const Divider(),
                            for (final part in group.value)
                              TextButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CatalogPartPage(
                                      part: part,
                                      onEvaluatePart: onEvaluatePart,
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(
                                  '${part.familyName == 'ISO/IEC 29110' ? part.code : part.displayCode} · ${part.title}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

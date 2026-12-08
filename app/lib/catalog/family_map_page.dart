import 'package:flutter/material.dart';

import '../design/app_theme.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de la familia')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth < 440
              ? constraints.maxWidth - 32
              : 350.0;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.navy, AppTheme.teal],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ESTRUCTURA DE LA NORMA',
                            style: TextStyle(
                              color: Color(0xFFC7EEEE),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            catalog.parts
                                .map((part) => part.familyName)
                                .toSet()
                                .join(' / '),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${catalog.parts.length} partes · ${groups.length} grupos temáticos',
                            style: const TextStyle(color: Color(0xFFE1F5F3)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final group in groups.entries)
                          SizedBox(
                            width: cardWidth,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      group.key,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${group.value.length} ${group.value.length == 1 ? 'parte' : 'partes'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const Divider(height: 20),
                                    for (final part in group.value)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton.icon(
                                          onPressed: () => Navigator.of(context)
                                              .push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      CatalogPartPage(
                                                        part: part,
                                                        onEvaluatePart:
                                                            onEvaluatePart,
                                                      ),
                                                ),
                                              ),
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            '${part.familyName == 'ISO/IEC 29110' ? part.code : part.displayCode} · ${part.title}',
                                            textAlign: TextAlign.left,
                                          ),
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
            ),
          );
        },
      ),
    );
  }
}

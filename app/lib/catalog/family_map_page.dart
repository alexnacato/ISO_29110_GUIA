import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
import 'catalog.dart';
import 'catalog_part_page.dart';

class FamilyMapPage extends StatelessWidget {
  const FamilyMapPage({required this.catalog, this.onEvaluatePart, super.key});

  final Catalog catalog;
  final ValueChanged<String>? onEvaluatePart;

  void _open(BuildContext context, CatalogPart part) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              CatalogPartPage(part: part, onEvaluatePart: onEvaluatePart),
        ),
      );

  Widget _hero() {
    final groups = catalog.parts.map((part) => part.group).toSet().length;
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
            bottom: -70,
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
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MonoLabel(
                  'Estructura de la familia',
                  color: AppTheme.green,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Mapa de la familia ISO/IEC 29110',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.06,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _StatPill('${catalog.parts.length} partes'),
                    _StatPill('$groups grupos temáticos'),
                    const _StatPill('Navega y abre cualquier ficha'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _node(BuildContext context, CatalogPart part, double width) {
    final label =
        '${part.familyName == 'ISO/IEC 29110' ? part.code : part.displayCode} · ${part.title}';
    return SizedBox(
      width: width,
      child: TextButton(
        onPressed: () => _open(context, part),
        style: TextButton.styleFrom(
          foregroundColor: AppTheme.ink,
          backgroundColor: AppTheme.surface,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.hairline),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppTheme.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.north_east, size: 15, color: AppTheme.green),
          ],
        ),
      ),
    );
  }

  Widget _groupLayer(
    BuildContext context,
    String heading,
    List<CatalogPart> parts,
    double available,
  ) {
    final columns = available >= 940
        ? 3
        : available >= 620
        ? 2
        : 1;
    const gap = 10.0;
    final nodeWidth = (available - (columns - 1) * gap) / columns;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppTheme.greenSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.green, width: 3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  heading,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              StatusTag(
                '${parts.length} ${parts.length == 1 ? 'parte' : 'partes'}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final part in parts) _node(context, part, nodeWidth - 5),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
      appBar: techAppBar(
        context,
        title: 'Mapa de la familia',
        kicker: 'Estructura normativa',
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth < 700 ? 16.0 : 32.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, 18, side, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kPageMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(),
                    const SizedBox(height: 18),
                    for (final group in groups.entries) ...[
                      LayoutBuilder(
                        builder: (context, box) => _groupLayer(
                          context,
                          group.key,
                          group.value,
                          box.maxWidth,
                        ),
                      ),
                      const SizedBox(height: 14),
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

class _StatPill extends StatelessWidget {
  const _StatPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
    decoration: BoxDecoration(
      color: AppTheme.surface.withValues(alpha: .85),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppTheme.hairline),
    ),
    child: MonoLabel(label, color: AppTheme.body),
  );
}

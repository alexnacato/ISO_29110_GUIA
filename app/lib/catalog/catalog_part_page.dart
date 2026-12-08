import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'catalog.dart';

class CatalogPartPage extends StatelessWidget {
  const CatalogPartPage({
    required this.part,
    this.openUrl,
    this.onEvaluatePart,
    super.key,
  });

  final CatalogPart part;
  final Future<bool> Function(Uri)? openUrl;
  final ValueChanged<String>? onEvaluatePart;

  Future<void> _openSource(BuildContext context, Uri url) async {
    bool opened;
    try {
      opened =
          await (openUrl?.call(url) ??
              launchUrl(url, mode: LaunchMode.externalApplication));
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la fuente oficial.')),
      );
    }
  }

  Widget _section(BuildContext context, String heading, String body) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(body),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ISO/IEC ${part.code}')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(part.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(part.group),
        if (onEvaluatePart != null) ...[
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => onEvaluatePart!(part.code),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('Evaluar esta norma'),
            ),
          ),
        ],
        if (part.details case final details?) ...[
          if (details.reviewStatus == CatalogReviewStatus.pending)
            Card(
              color: const Color(0xFFFFF4DD),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Ficha en revisión. Contenido preparado a partir de las fuentes indicadas; falta la aprobación final del equipo.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          _section(context, 'Edición', details.edition),
          _section(context, 'Introducción', details.introduction),
          _section(context, 'Propósito', details.purpose),
          if (details.audience.isNotEmpty)
            _section(context, 'Audiencia', details.audience),
          _section(context, 'Perfiles', details.profiles),
          _section(context, 'Contenido', details.content),
          if (details.relationships.isNotEmpty)
            _section(
              context,
              'Relación con otras partes',
              details.relationships,
            ),
          _section(context, 'Referencia', details.citation),
          _section(context, 'Fecha de consulta', details.consultedOn),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () => _openSource(context, details.sourceUrl),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Descargar o consultar norma'),
              ),
              Chip(
                label: Text(switch (details.access) {
                  CatalogAccess.free => 'Gratuito',
                  CatalogAccess.paid => 'De pago',
                  CatalogAccess.institutional => 'Institucional',
                }),
              ),
            ],
          ),
        ] else
          _section(
            context,
            'Estado',
            'Ficha en revisión. La información y el enlace se publicarán después de verificar las fuentes.',
          ),
      ],
    ),
  );
}

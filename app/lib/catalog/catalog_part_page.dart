import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/app_theme.dart';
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
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(body, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );

  Widget _meta(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.teal,
            letterSpacing: 1,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );

  Widget _details(BuildContext context, CatalogPartDetails details, bool wide) {
    final overview = Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acerca de esta parte',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            _section(context, 'Introducción', details.introduction),
            _section(context, 'Propósito', details.purpose),
            _section(context, 'Perfiles', details.profiles),
            _section(context, 'Contenido', details.content),
            if (details.relationships.isNotEmpty)
              _section(
                context,
                'Relación con otras partes',
                details.relationships,
              ),
          ],
        ),
      ),
    );
    final technical = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ficha técnica',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 23),
            _meta(context, 'Edición', details.edition),
            if (details.audience.isNotEmpty)
              _meta(context, 'Audiencia', details.audience),
            _meta(context, 'Referencia', details.citation),
            _meta(context, 'Fecha de consulta', details.consultedOn),
            const Divider(),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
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
          ],
        ),
      ),
    );
    if (!wide) {
      return Column(
        children: [overview, const SizedBox(height: 16), technical],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: overview),
        const SizedBox(width: 18),
        Expanded(flex: 4, child: technical),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(part.displayCode)),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(wide ? 32 : 18, 14, wide ? 32 : 18, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(wide ? 32 : 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PARTE · ${part.displayCode}',
                            style: const TextStyle(
                              color: AppTheme.teal,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .6,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            part.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${part.familyName} · ${part.group}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          if (onEvaluatePart != null) ...[
                            const SizedBox(height: 23),
                            FilledButton.icon(
                              onPressed: () => onEvaluatePart!(part.code),
                              icon: const Icon(Icons.fact_check_outlined),
                              label: const Text('Evaluar esta norma'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (part.details?.reviewStatus ==
                      CatalogReviewStatus.pending) ...[
                    Card(
                      color: const Color(0xFFFFF4DD),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            const Icon(Icons.rate_review_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Ficha en revisión. El contenido y la fuente están disponibles; falta la aprobación final del equipo.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  if (part.details case final details?)
                    _details(context, details, wide)
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.fact_check_outlined,
                              color: AppTheme.teal,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Contenido pendiente de revisión',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Ficha en revisión. La información y el enlace se publicarán después de verificar las fuentes.',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

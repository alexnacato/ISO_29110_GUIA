import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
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

  static const _publishedEditions = <String, (String, String)>{
    '29110-5-1-3': ('TR 2017', 'https://www.iso.org/standard/69603.html'),
    '29110-5-1-4': ('TR 2018', 'https://www.iso.org/standard/72898.html'),
    '29110-5-3': ('TR 2018', 'https://www.iso.org/standard/69049.html'),
    '29110-5-6-1': ('TR 2015', 'https://www.iso.org/standard/66342.html'),
    '29110-5-6-2': ('TR 2014', 'https://www.iso.org/standard/63371.html'),
  };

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

  String _accessLabel(CatalogAccess access) => switch (access) {
    CatalogAccess.free => 'Gratuito',
    CatalogAccess.paid => 'De pago',
    CatalogAccess.institutional => 'Institucional',
  };

  Widget _editorialSection(
    BuildContext context, {
    required String index,
    required String heading,
    required String body,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.greenSoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                index,
                style: const TextStyle(
                  color: AppTheme.greenDark,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(heading, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 8),
        Text(body, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );

  Widget _metaRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 104, child: MonoLabel(label, color: AppTheme.green)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
        ),
      ],
    ),
  );

  Widget _accessBadge(CatalogAccess access) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: AppTheme.greenSoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      _accessLabel(access),
      style: const TextStyle(
        color: AppTheme.greenDark,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _technicalPanel(BuildContext context, CatalogPartDetails details) =>
      SurfacePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PanelHeader(kicker: 'Registro', title: 'Ficha técnica'),
            const SizedBox(height: 12),
            const TechRule(),
            _metaRow('Edición', details.edition),
            if (details.audience.isNotEmpty)
              _metaRow('Audiencia', details.audience),
            _metaRow('Referencia', details.citation),
            _metaRow('Consulta', details.consultedOn),
            const SizedBox(height: 8),
            const TechRule(),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => _openSource(context, details.sourceUrl),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(
                    _publishedEditions.containsKey(part.code)
                        ? 'Consultar reemplazo en publicación'
                        : 'Descargar o consultar norma',
                  ),
                ),
                if (_publishedEditions[part.code] case final published?)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _openSource(context, Uri.parse(published.$2)),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text('Consultar edición publicada ${published.$1}'),
                  ),
                _accessBadge(details.access),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Fuente oficial consultada en la fecha indicada. El contenido de esta ficha resume la '
              'información publicada por el organismo emisor.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );

  Widget _overviewPanel(BuildContext context, CatalogPartDetails details) =>
      SurfacePanel(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PanelHeader(
              kicker: 'Contenido',
              title: 'Acerca de esta parte',
            ),
            const SizedBox(height: 20),
            _editorialSection(
              context,
              index: '01',
              heading: 'Introducción',
              body: details.introduction,
            ),
            _editorialSection(
              context,
              index: '02',
              heading: 'Propósito',
              body: details.purpose,
            ),
            _editorialSection(
              context,
              index: '03',
              heading: 'Perfiles',
              body: details.profiles,
            ),
            _editorialSection(
              context,
              index: '04',
              heading: 'Contenido',
              body: details.content,
            ),
            if (details.relationships.isNotEmpty)
              _editorialSection(
                context,
                index: '05',
                heading: 'Relación con otras partes',
                body: details.relationships,
              ),
          ],
        ),
      );

  Widget _header(BuildContext context, bool wide) {
    final pending = part.details?.reviewStatus == CatalogReviewStatus.pending;
    return Container(
      width: double.infinity,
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
            right: -40,
            top: -60,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.gold.withValues(alpha: .16),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 32 : 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MonoLabel(
                  'Parte normativa · ${part.code}',
                  color: AppTheme.green,
                ),
                const SizedBox(height: 12),
                Text(
                  part.title,
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: wide ? 36 : 26,
                    fontWeight: FontWeight.w800,
                    height: 1.06,
                    letterSpacing: -1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${part.familyName} · ${part.group}',
                  style: const TextStyle(
                    color: AppTheme.body,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onEvaluatePart != null)
                      FilledButton.icon(
                        onPressed: () => onEvaluatePart!(part.code),
                        icon: const Icon(Icons.fact_check_outlined, size: 18),
                        label: const Text('Evaluar esta norma'),
                      ),
                    if (pending)
                      const StatusTag('En revisión', tone: TagTone.warn)
                    else if (part.details != null)
                      StatusTag(
                        part.details!.access == CatalogAccess.free
                            ? 'Acceso libre'
                            : 'Consulta de pago',
                        tone: TagTone.dark,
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

  Widget _pendingBanner(BuildContext context) => SurfacePanel(
    color: const Color(0xFFFBF3DE),
    borderColor: const Color(0xFFE0C98A),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.rate_review_outlined, size: 20, color: AppTheme.warn),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Ficha en revisión. El contenido y la fuente están disponibles; '
            'falta la aprobación final del equipo.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    ),
  );

  Widget _missingDetails(BuildContext context) => SurfacePanel(
    padding: const EdgeInsets.all(26),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.fact_check_outlined, color: AppTheme.green, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contenido pendiente de revisión',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Ficha en revisión. La información y el enlace se publicarán '
                'después de verificar las fuentes.',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: part.displayCode,
      kicker: 'Documento normativo',
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final details = part.details;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 18, wide ? 32 : 16, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kPageMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context, wide),
                  const SizedBox(height: 18),
                  if (details != null &&
                      details.reviewStatus == CatalogReviewStatus.pending) ...[
                    _pendingBanner(context),
                    const SizedBox(height: 18),
                  ],
                  if (details != null)
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: _overviewPanel(context, details),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 4,
                            child: _technicalPanel(context, details),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _overviewPanel(context, details),
                          const SizedBox(height: 16),
                          _technicalPanel(context, details),
                        ],
                      )
                  else
                    _missingDetails(context),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

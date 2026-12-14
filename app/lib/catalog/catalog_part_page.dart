import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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

  Widget _technicalPanel(BuildContext context, CatalogPartDetails details) =>
      SurfacePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PanelHeader(kicker: 'Registro', title: 'Ficha técnica'),
            const SizedBox(height: 12),
            const TechRule(),
            _metaRow('Edición publicada', details.edition),
            if (details.audience.isNotEmpty)
              _metaRow('Audiencia', details.audience),
            _metaRow('Referencia', details.citation),
            _metaRow('Consulta', details.verifiedOn ?? details.consultedOn),
            const SizedBox(height: 8),
            const TechRule(),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _openSource(context, details.sourceUrl),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(switch (details.access) {
                CatalogAccess.free => 'Obtener edición gratuita',
                CatalogAccess.paid => 'Consultar edición de pago',
                CatalogAccess.institutional => 'Consultar acceso institucional',
              }),
            ),
            if (details.updates.isNotEmpty) ...[
              const SizedBox(height: 20),
              const TechRule(),
              const SizedBox(height: 14),
              Text(
                'Actualizaciones de la edición',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final update in details.updates) ...[
                const SizedBox(height: 12),
                StatusTag(
                  update.status.label,
                  tone: TagTone.neutral,
                  uppercase: false,
                ),
                const SizedBox(height: 6),
                Text(
                  update.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(update.note),
                TextButton.icon(
                  onPressed: () => _openSource(context, update.sourceUrl),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(switch (update.status) {
                    CatalogUpdateStatus.replacementInPublication =>
                      'Consultar proyecto en ISO',
                    CatalogUpdateStatus.amendmentInDevelopment =>
                      'Consultar proyecto de enmienda',
                    CatalogUpdateStatus.publishedAmendment =>
                      'Consultar enmienda publicada',
                  }),
                ),
              ],
            ],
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
                    if (part.details case final details?)
                      StatusTag(
                        _accessLabel(details.access),
                        tone: details.access == CatalogAccess.free
                            ? TagTone.ok
                            : TagTone.neutral,
                        uppercase: false,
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
            'Ficha en revisión editorial. El acceso mostrado corresponde al documento publicado.',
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
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Consultar estructura de la lista'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _ChecklistStructure(code: part.code),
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

class _ChecklistStructure extends StatefulWidget {
  const _ChecklistStructure({required this.code});
  final String code;

  @override
  State<_ChecklistStructure> createState() => _ChecklistStructureState();
}

class _ChecklistStructureState extends State<_ChecklistStructure> {
  late final structure = _load();

  Future<Map<String, dynamic>?> _load() async {
    final uri = Uri.base.resolve(
      '/api/library/checklists/${Uri.encodeComponent(widget.code)}',
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) throw StateError('Lista no disponible');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Estructura de la lista de verificación'),
    scrollable: true,
    content: SizedBox(
      width: 460,
      child: FutureBuilder(
        future: structure,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError)
            return const Text('No se pudo consultar la lista.');
          final data = snapshot.data;
          if (data == null)
            return const Text('Esta ficha aún no tiene una lista activa.');
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${data['version']} · ${data['itemCount']} preguntas'),
              if (data['reviewed'] != true) const Text('Lista preliminar'),
              const SizedBox(height: 8),
              for (final section in (data['sections'] as Map).entries)
                Text('${section.key} · ${section.value}'),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cerrar'),
      ),
    ],
  );
}

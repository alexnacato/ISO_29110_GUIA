import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../design/app_theme.dart';
import '../design/ui.dart';
import '../session/session_client.dart';

class CatalogAdminPage extends StatefulWidget {
  const CatalogAdminPage({
    required this.session,
    this.client,
    this.baseUri,
    super.key,
  });
  final SessionData session;
  final http.Client? client;
  final Uri? baseUri;

  @override
  State<CatalogAdminPage> createState() => _CatalogAdminPageState();
}

class _CatalogAdminPageState extends State<CatalogAdminPage> {
  late final http.Client client = widget.client ?? http.Client();
  late final Uri uri = (widget.baseUri ?? Uri.base).resolve(
    '/api/admin/catalog',
  );
  List<Map<String, dynamic>> versions = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (widget.client == null) client.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await client.get(uri);
      if (response.statusCode != 200) throw StateError('No autorizado');
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        versions = (json['versions'] as List).cast<Map<String, dynamic>>();
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo cargar el catálogo administrable. Comprueba tu sesión de administrador.';
        });
      }
    }
  }

  Future<void> _edit([Map<String, dynamic>? original]) async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _VersionEditor(original: original),
    );
    if (data == null || !mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await client.post(
        uri,
        headers: {
          'content-type': 'application/json',
          'x-csrf-token': widget.session.csrfToken,
        },
        body: jsonEncode(data),
      );
      if (response.statusCode != 201) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw StateError(body['error'] as String? ?? 'No se pudo guardar.');
      }
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Versión creada como preliminar.')),
        );
      }
    } catch (failure) {
      if (mounted) {
        setState(() {
          loading = false;
          error = failure is StateError
              ? failure.message
              : 'No se pudo guardar la versión.';
        });
      }
    }
  }

  Widget _versionCard(Map<String, dynamic> value) {
    final isReviewed = value['reviewedAt'] != null;
    final sections = (value['sections'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final groups = sections.map((item) => item['section']).toSet().length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfacePanel(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            iconColor: AppTheme.greenDark,
            collapsedIconColor: AppTheme.muted,
            leading: Icon(
              isReviewed ? Icons.verified_outlined : Icons.pending_outlined,
              color: isReviewed ? AppTheme.ok : AppTheme.warn,
            ),
            title: Text(
              '${value['partCode']} · ${value['version']}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              '${value['itemCount']} ítems · $groups apartados · ${isReviewed ? 'revisión registrada' : 'preliminar'}',
            ),
            children: [
              const TechRule(),
              for (final item in sections)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppTheme.hairline),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MonoLabel(
                        '${item['code']} · ${item['section']}',
                        color: AppTheme.greenDark,
                        size: 10,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item['question']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Fuente declarada: ${item['source']}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _edit(value),
                  icon: const Icon(Icons.content_copy_outlined, size: 18),
                  label: const Text('Clonar y editar en nueva versión'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: 'Normas, apartados e ítems',
      kicker: 'Catálogo versionado',
    ),
    body: loading
        ? const LoadingView(message: 'Cargando catálogo')
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const MonoLabel(
                              'Administración',
                              color: AppTheme.green,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Catálogo versionado',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _edit(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Añadir norma'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const SurfacePanel(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Usa el código de la parte normativa como norma, “apartado” como proceso o sección, y cada pregunta como ítem evaluable. Los cambios crean una versión nueva y no alteran evaluaciones existentes. Las versiones creadas aquí quedan marcadas como preliminares hasta que una revisión documental registre su aprobación.',
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.danger.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: AppTheme.danger.withValues(alpha: .4),
                        ),
                      ),
                      child: Text(
                        error!,
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (versions.isEmpty)
                    const SurfacePanel(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      child: Text('No hay versiones cargadas.'),
                    )
                  else
                    for (final value in versions) _versionCard(value),
                ],
              ),
            ),
          ),
  );
}

class _FieldSet {
  _FieldSet([Map<String, dynamic>? source])
    : code = TextEditingController(text: source?['code'] as String? ?? ''),
      section = TextEditingController(
        text: source?['section'] as String? ?? '',
      ),
      question = TextEditingController(
        text: source?['question'] as String? ?? '',
      ),
      evidence = TextEditingController(
        text: source?['expectedEvidence'] as String? ?? '',
      ),
      role = TextEditingController(
        text: source?['responsibleRole'] as String? ?? '',
      ),
      source = TextEditingController(text: source?['source'] as String? ?? ''),
      sourceUrl = TextEditingController(
        text: source?['sourceUrl'] as String? ?? '',
      );
  final TextEditingController code,
      section,
      question,
      evidence,
      role,
      source,
      sourceUrl;
  Map<String, String> toJson() => {
    'code': code.text.trim(),
    'section': section.text.trim(),
    'question': question.text.trim(),
    'expectedEvidence': evidence.text.trim(),
    'responsibleRole': role.text.trim(),
    'source': source.text.trim(),
    'sourceUrl': sourceUrl.text.trim(),
  };
  void dispose() {
    code.dispose();
    section.dispose();
    question.dispose();
    evidence.dispose();
    role.dispose();
    source.dispose();
    sourceUrl.dispose();
  }
}

class _VersionEditor extends StatefulWidget {
  const _VersionEditor({this.original});
  final Map<String, dynamic>? original;
  @override
  State<_VersionEditor> createState() => _VersionEditorState();
}

class _VersionEditorState extends State<_VersionEditor> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController part = TextEditingController(
    text: widget.original?['partCode'] as String? ?? '29110-',
  );
  late final List<_FieldSet> items = [
    for (final item
        in (widget.original?['sections'] as List? ?? const [])
            .cast<Map<String, dynamic>>())
      _FieldSet(item),
    if (widget.original == null) _FieldSet(),
  ];

  @override
  void dispose() {
    part.dispose();
    for (final item in items) {
      item.dispose();
    }
    super.dispose();
  }

  Widget _input(
    String label,
    TextEditingController controller, {
    int lines = 1,
    String? hint,
    bool requiredField = true,
    bool partCode = false,
    bool itemCode = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: requiredField ? '$label *' : label,
        hintText: hint,
      ),
      validator: (raw) {
        final value = raw?.trim() ?? '';
        if (requiredField && value.isEmpty) return 'Este campo es obligatorio.';
        if (partCode &&
            value.isNotEmpty &&
            !RegExp(r'^[A-Za-z0-9][A-Za-z0-9._/ -]{1,63}$').hasMatch(value)) {
          return 'Usa entre 2 y 64 letras, números o . _ / -';
        }
        if (itemCode &&
            value.isNotEmpty &&
            items.where((item) => item.code.text.trim() == value).length > 1) {
          return 'Este código está repetido en la lista.';
        }
        if (!requiredField && value.isNotEmpty) {
          final uri = Uri.tryParse(value);
          if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
            return 'Introduce una URL HTTPS válida.';
          }
        }
        return null;
      },
    ),
  );

  void _submit() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(RegExp(r'[^0-9]'), '')
        .substring(0, 14);
    Navigator.of(context).pop({
      'partCode': part.text.trim(),
      'version': 'preliminar-admin-$stamp',
      'items': items.map((item) => item.toJson()).toList(),
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.original == null
          ? 'Añadir norma y apartados'
          : 'Nueva versión de ${widget.original!['partCode']}',
    ),
    content: SizedBox(
      width: 640,
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Esta versión quedará preliminar. Añade solo contenido propio o con fuente legítima disponible.',
              ),
              const SizedBox(height: 14),
              _input(
                'Código de la norma o parte',
                part,
                hint: 'Ejemplo: 29110-5-1-2',
                partCode: true,
              ),
              for (var index = 0; index < items.length; index++)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.raised,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: AppTheme.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MonoLabel(
                              'Ítem ${index + 1}',
                              color: AppTheme.greenDark,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Eliminar ítem',
                            onPressed: items.length == 1
                                ? null
                                : () {
                                    setState(() {
                                      items.removeAt(index).dispose();
                                    });
                                  },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      _input(
                        'Código del ítem',
                        items[index].code,
                        hint: 'Ejemplo: GP-01',
                        itemCode: true,
                      ),
                      _input('Apartado / proceso', items[index].section),
                      _input(
                        'Pregunta de evaluación',
                        items[index].question,
                        lines: 3,
                      ),
                      _input(
                        'Evidencia esperada',
                        items[index].evidence,
                        lines: 2,
                      ),
                      _input('Rol responsable', items[index].role),
                      _input(
                        'Referencia de fuente y cláusula',
                        items[index].source,
                        lines: 2,
                      ),
                      _input(
                        'URL oficial de la fuente (HTTPS, opcional)',
                        items[index].sourceUrl,
                        hint: 'https://www.iso.org/standard/...',
                        requiredField: false,
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => items.add(_FieldSet())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir ítem'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Guardar versión')),
    ],
  );
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Normas, apartados e ítems')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: loading ? null : () => _edit(),
      icon: const Icon(Icons.add),
      label: const Text('Añadir norma'),
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 92),
            children: [
              Text(
                'Catálogo versionado',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Usa el código de la parte normativa como norma, “apartado” como proceso o sección, y cada pregunta como ítem evaluable. Los cambios crean una versión nueva y no alteran evaluaciones existentes. Las versiones creadas aquí quedan marcadas como preliminares hasta que una revisión documental registre su aprobación.',
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              if (versions.isEmpty)
                const Text('No hay versiones cargadas.')
              else
                ...versions.map((value) {
                  final isReviewed = value['reviewedAt'] != null;
                  final sections = (value['sections'] as List? ?? const [])
                      .cast<Map<String, dynamic>>();
                  final groups = sections
                      .map((item) => item['section'])
                      .toSet()
                      .length;
                  return Card(
                    child: ExpansionTile(
                      leading: Icon(
                        isReviewed
                            ? Icons.verified_outlined
                            : Icons.pending_outlined,
                      ),
                      title: Text('${value['partCode']} · ${value['version']}'),
                      subtitle: Text(
                        '${value['itemCount']} ítems · $groups apartados · ${isReviewed ? 'revisión registrada' : 'preliminar'}',
                      ),
                      children: [
                        for (final item in sections)
                          ListTile(
                            dense: true,
                            title: Text('${item['code']} · ${item['section']}'),
                            subtitle: Text(
                              '${item['question']}\nFuente declarada: ${item['source']}',
                            ),
                            isThreeLine: true,
                          ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OutlinedButton.icon(
                            onPressed: () => _edit(value),
                            icon: const Icon(Icons.content_copy_outlined),
                            label: const Text(
                              'Clonar y editar en nueva versión',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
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
  bool get hasMissingRequiredField => [
    code,
    section,
    question,
    evidence,
    role,
    source,
  ].any((controller) => controller.text.trim().isEmpty);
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
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  void _submit() {
    if (part.text.trim().isEmpty ||
        items.isEmpty ||
        items.any((item) => item.hasMissingRequiredField)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos de la norma y sus ítems.'),
        ),
      );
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Esta versión quedará preliminar. Añade solo contenido propio o con fuente legítima disponible.',
            ),
            const SizedBox(height: 14),
            _input(
              'Código de la norma o parte',
              part,
              hint: 'ISO/IEC 29110-5-1-2',
            ),
            for (var index = 0; index < items.length; index++)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ítem ${index + 1}',
                              style: Theme.of(context).textTheme.titleMedium,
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
                      _input('Código del ítem', items[index].code),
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
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => items.add(_FieldSet())),
                icon: const Icon(Icons.add),
                label: const Text('Añadir ítem'),
              ),
            ),
          ],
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

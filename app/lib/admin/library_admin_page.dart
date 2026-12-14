import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../design/ui.dart';
import '../session/session_client.dart';
import 'catalog_admin_page.dart';

class LibraryAdminPage extends StatefulWidget {
  const LibraryAdminPage({required this.session, super.key});

  final SessionData session;

  @override
  State<LibraryAdminPage> createState() => _LibraryAdminPageState();
}

class _LibraryAdminPageState extends State<LibraryAdminPage> {
  final client = http.Client();
  List<Map<String, dynamic>> families = [];
  List<Map<String, dynamic>> parts = [];
  bool busy = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  Future<void> _load() => _request();

  Future<void> _request({String? resource, Map<String, Object?>? data}) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final url = Uri.base.resolve(
        '/api/admin/library${resource == null ? '' : '/$resource'}',
      );
      final response = resource == null
          ? await client.get(url)
          : await client.put(
              url,
              headers: {
                'content-type': 'application/json',
                'x-csrf-token': widget.session.csrfToken,
              },
              body: jsonEncode(data),
            );
      if (!mounted) return;
      if (response.statusCode != 200) {
        var message = 'No se pudo guardar o consultar la biblioteca.';
        if (response.headers['content-type']?.contains('application/json') ==
            true) {
          final returned = jsonDecode(response.body) as Map<String, dynamic>;
          message = returned['error'] as String? ?? message;
        }
        setState(() {
          error = message;
          busy = false;
        });
        return;
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() {
        families = (json['families'] as List).cast<Map<String, dynamic>>();
        parts = (json['parts'] as List).cast<Map<String, dynamic>>();
        busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = 'No se pudo conectar con la biblioteca.';
      });
    }
  }

  Future<void> _edit(String resource, [Map<String, dynamic>? current]) async {
    final value = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => _LibraryEditor(
        family: resource == 'families',
        current: current,
        families: families,
      ),
    );
    if (value == null || !mounted) return;
    await _request(resource: resource, data: value);
  }

  Future<void> _toggle(String resource, Map<String, dynamic> current) async {
    final field = resource == 'families' ? 'archived' : 'partArchived';
    final archived = current[field] != true;
    if (archived) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            resource == 'families' ? '¿Archivar familia?' : '¿Archivar ficha?',
          ),
          content: const Text(
            'El contenido se ocultará de la biblioteca y de las nuevas evaluaciones. El historial seguirá disponible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Archivar'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
    }
    await _request(
      resource: resource,
      data: {...current, 'archived': archived},
    );
  }

  Widget _row(String resource, Map<String, dynamic> entry) {
    final family = resource == 'families';
    final archived = entry[family ? 'archived' : 'partArchived'] == true;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${entry[family ? 'name' : 'title']}'),
      subtitle: Text(
        '${entry['code']}${archived ? ' · Archivada' : (!family && entry['archived'] == true ? ' · Familia archivada' : '')}',
      ),
      trailing: entry['code'] == '29110' && family
          ? null
          : PopupMenuButton<String>(
              tooltip: 'Gestionar ${family ? 'familia' : 'ficha'}',
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Editar')),
                if (!family)
                  const PopupMenuItem(
                    value: 'checklist',
                    child: Text('Gestionar lista de verificación'),
                  ),
                PopupMenuItem(
                  value: 'archive',
                  child: Text(archived ? 'Restaurar' : 'Archivar'),
                ),
              ],
              onSelected: (action) async {
                if (action == 'edit') {
                  await _edit(resource, entry);
                } else if (action == 'archive') {
                  await _toggle(resource, entry);
                } else {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CatalogAdminPage(
                        session: widget.session,
                        partCode: entry['code'] as String,
                      ),
                    ),
                  );
                }
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(context, title: 'Familias y fichas públicas'),
    body: busy
        ? const LoadingView(message: 'Cargando biblioteca')
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (error case final message?)
                    ErrorView(message: message, onRetry: _load),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _edit('families'),
                        icon: const Icon(Icons.create_new_folder_outlined),
                        label: const Text('Nueva familia'),
                      ),
                      OutlinedButton.icon(
                        onPressed: families.isEmpty
                            ? null
                            : () => _edit('parts'),
                        icon: const Icon(Icons.note_add_outlined),
                        label: const Text('Publicar ficha'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SurfacePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Familias',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        for (final family in families) _row('families', family),
                        const Divider(),
                        Text(
                          'Fichas administradas',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (parts.isEmpty)
                          const Text(
                            'Aún no hay fichas creadas desde administración.',
                          ),
                        for (final part in parts) _row('parts', part),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
  );
}

class _LibraryEditor extends StatefulWidget {
  const _LibraryEditor({
    required this.family,
    required this.current,
    required this.families,
  });
  final bool family;
  final Map<String, dynamic>? current;
  final List<Map<String, dynamic>> families;

  @override
  State<_LibraryEditor> createState() => _LibraryEditorState();
}

class _LibraryEditorState extends State<_LibraryEditor> {
  static const partFields = <String, (String, int, bool)>{
    'title': ('Título', 220, true),
    'group': ('Categoría', 100, true),
    'edition': ('Edición', 80, true),
    'introduction': ('Introducción', 4000, true),
    'purpose': ('Propósito', 4000, true),
    'audience': ('Audiencia', 4000, false),
    'profiles': ('Perfiles', 4000, true),
    'content': ('Contenido', 6000, true),
    'relationships': ('Relación con otras partes', 4000, false),
    'citation': ('Cita', 2000, true),
    'sourceUrl': ('Enlace oficial HTTPS', 2048, true),
    'consultedOn': ('Fecha de consulta', 40, true),
  };
  final form = GlobalKey<FormState>();
  late final fields = {
    'code': ('Código', 64, true),
    if (widget.family)
      'name': ('Nombre de la familia', 100, true)
    else
      ...partFields,
  };
  late final inputs = {
    for (final key in fields.keys)
      key: TextEditingController(text: widget.current?[key] as String? ?? ''),
  };
  late String familyCode = widget.current?['familyCode'] as String? ?? '29110';
  late String access = widget.current?['access'] as String? ?? 'paid';

  @override
  void dispose() {
    for (final input in inputs.values) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.family ? 'Familia de normas' : 'Ficha de biblioteca'),
    scrollable: true,
    content: SizedBox(
      width: 600,
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.family) ...[
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: familyCode,
                decoration: const InputDecoration(labelText: 'Familia'),
                items: [
                  for (final family in widget.families)
                    if (family['archived'] != true ||
                        family['code'] == familyCode)
                      DropdownMenuItem(
                        value: family['code'] as String,
                        child: Text(family['name'] as String),
                      ),
                ],
                onChanged: (value) => setState(() => familyCode = value!),
              ),
              DropdownButtonFormField<String>(
                initialValue: access,
                decoration: const InputDecoration(labelText: 'Tipo de acceso'),
                items: const [
                  DropdownMenuItem(value: 'free', child: Text('Libre')),
                  DropdownMenuItem(value: 'paid', child: Text('De pago')),
                  DropdownMenuItem(
                    value: 'institutional',
                    child: Text('Institucional'),
                  ),
                ],
                onChanged: (value) => setState(() => access = value!),
              ),
            ],
            for (final entry in fields.entries)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextFormField(
                  controller: inputs[entry.key],
                  readOnly: entry.key == 'code' && widget.current != null,
                  decoration: InputDecoration(
                    labelText: '${entry.value.$1}${entry.value.$3 ? ' *' : ''}',
                  ),
                  maxLines: entry.value.$2 >= 4000 ? 3 : 1,
                  validator: (raw) {
                    final text = raw?.trim() ?? '';
                    if (entry.value.$3 && text.isEmpty)
                      return 'Campo obligatorio.';
                    if (text.length > entry.value.$2)
                      return 'Máximo ${entry.value.$2} caracteres.';
                    if (entry.key == 'code' &&
                        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$')
                            .hasMatch(text)) {
                      return 'Usa letras, números, puntos o guiones.';
                    }
                    if (entry.key == 'sourceUrl') {
                      final uri = Uri.tryParse(text);
                      if (uri == null ||
                          uri.scheme != 'https' ||
                          uri.host.isEmpty)
                        return 'Introduce un enlace HTTPS.';
                    }
                    return null;
                  },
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
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) return;
          Navigator.pop(context, <String, Object?>{
            for (final entry in inputs.entries)
              entry.key: entry.value.text.trim(),
            if (!widget.family) ...{'familyCode': familyCode, 'access': access},
            'archived':
                widget.current?[widget.family ? 'archived' : 'partArchived'] ==
                true,
          });
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}

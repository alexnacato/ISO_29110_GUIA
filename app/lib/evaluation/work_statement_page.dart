import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../design/ui.dart';

class WorkStatementPage extends StatefulWidget {
  const WorkStatementPage({
    required this.organizationId,
    required this.organizationName,
    required this.csrfToken,
    super.key,
  });

  final int organizationId;
  final String organizationName;
  final String csrfToken;

  @override
  State<WorkStatementPage> createState() => _WorkStatementPageState();
}

class _WorkStatementPageState extends State<WorkStatementPage> {
  final client = http.Client();
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final description = TextEditingController();
  late final path =
      '/api/organizations/${widget.organizationId}/work-statement';
  bool busy = true;
  bool canSubmit = false;
  bool loaded = false;
  Map<String, dynamic>? statement;
  Uint8List? document;
  String? filename;
  String? message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    client.close();
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => busy = true);
    try {
      final response = await client.get(Uri.base.resolve(path));
      if (!mounted) return;
      if (response.statusCode != 200) throw StateError('No disponible');
      setState(() => _apply(response));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        message = 'No se pudo consultar el enunciado del trabajo.';
      });
    }
  }

  void _apply(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    statement = data['statement'] as Map<String, dynamic>?;
    canSubmit = data['canSubmit'] == true;
    title.text = statement?['title'] as String? ?? '';
    description.text = statement?['description'] as String? ?? '';
    document = null;
    filename = null;
    loaded = true;
    busy = false;
    message = null;
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result.isEmpty || !mounted) return;
      final selected = result.single;
      final size = await selected.length();
      if (!mounted || busy) return;
      if (size == null || size == 0 || size > 5 * 1024 * 1024) {
        setState(() => message = 'Selecciona un PDF de hasta 5 MB.');
        return;
      }
      final bytes = await selected.readAsBytes();
      if (!mounted || busy) return;
      setState(() {
        document = bytes;
        filename = selected.name;
        message = null;
      });
    } catch (_) {
      if (mounted)
        setState(() => message = 'No se pudo abrir el PDF seleccionado.');
    }
  }

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final response = await client.put(
        Uri.base.resolve(path),
        headers: {
          'content-type': 'application/json',
          'x-csrf-token': widget.csrfToken,
        },
        body: jsonEncode({
          'title': title.text.trim(),
          'description': description.text.trim(),
          if (document case final bytes?) 'document': base64Encode(bytes),
        }),
      );
      if (!mounted) return;
      setState(() {
        if (response.statusCode == 200) {
          _apply(response);
          message = 'Enunciado guardado.';
        } else {
          busy = false;
          message = response.statusCode == 400 || response.statusCode == 413
              ? 'Revisa los campos y verifica que el archivo sea un PDF de hasta 5 MB.'
              : 'No se pudo guardar. Comprueba tu sesión y tus permisos.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        message = 'No se pudo guardar el enunciado del trabajo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(context, title: 'Enunciado del trabajo'),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.organizationName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SurfacePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (loaded && canSubmit)
                    Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: title,
                            enabled: !busy,
                            maxLength: 160,
                            decoration: const InputDecoration(
                              labelText: 'Título',
                            ),
                            validator: (value) =>
                                (value ?? '').trim().length < 3
                                ? 'Introduce al menos tres caracteres.'
                                : null,
                          ),
                          TextFormField(
                            controller: description,
                            enabled: !busy,
                            maxLength: 4000,
                            minLines: 4,
                            maxLines: 8,
                            decoration: const InputDecoration(
                              labelText: 'Alcance y entregables',
                            ),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? 'Describe el trabajo acordado.'
                                : null,
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton(
                                onPressed: busy ? null : _pickFile,
                                child: Text(
                                  filename ?? 'Adjuntar PDF (hasta 5 MB)',
                                ),
                              ),
                              FilledButton(
                                onPressed: busy ? null : _save,
                                child: const Text('Guardar enunciado'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else if (loaded && statement == null)
                    const Text(
                      'La organización aún no tiene un enunciado del trabajo.',
                    )
                  else if (statement case final data?) ...[
                    Text(
                      data['title'] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(data['description'] as String),
                  ],
                  if (statement case final data?) ...[
                    const SizedBox(height: 12),
                    Text('Última actualización por ${data['submittedBy']}'),
                    if (data['hasDocument'] == 1)
                      TextButton.icon(
                        onPressed: () =>
                            launchUrl(Uri.base.resolve('$path/document')),
                        icon: const Icon(Icons.download_outlined),
                        label: const Text('Descargar PDF del enunciado'),
                      ),
                  ],
                  if (busy) const LinearProgressIndicator(),
                  if (message != null) Text(message!),
                  if (!loaded && !busy)
                    TextButton(
                      onPressed: _load,
                      child: const Text('Reintentar'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

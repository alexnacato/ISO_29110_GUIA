import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'evaluation_client.dart';

const _maxFileBytes = 10 * 1024 * 1024;
const _mediaTypes = <String, String>{
  'pdf': 'application/pdf',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
};

class EvidenceFilesDialog extends StatefulWidget {
  const EvidenceFilesDialog({
    required this.evaluationId,
    required this.itemId,
    required this.client,
    required this.canEdit,
    required this.csrfToken,
    this.pickFile,
    this.openUrl,
    super.key,
  });

  final int evaluationId;
  final int itemId;
  final EvaluationClient client;
  final bool canEdit;
  final String csrfToken;
  final Future<PlatformFile?> Function()? pickFile;
  final Future<bool> Function(Uri)? openUrl;

  @override
  State<EvidenceFilesDialog> createState() => _EvidenceFilesDialogState();
}

class _EvidenceFilesDialogState extends State<EvidenceFilesDialog> {
  final description = TextEditingController();
  List<EvidenceFileRecord> files = const [];
  PlatformFile? selected;
  bool busy = true;
  bool changed = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final loaded = await widget.client.evidenceFiles(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
      );
      if (!mounted) return;
      setState(() {
        files = loaded;
        busy = false;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudieron cargar los archivos.';
        });
      }
    }
  }

  Future<void> _pick() async {
    try {
      final file =
          await (widget.pickFile?.call() ??
              FilePicker.pickFile(
                type: FileType.custom,
                allowedExtensions: _mediaTypes.keys.toList(),
              ));
      if (!mounted || file == null) return;
      final extension = file.name.split('.').last.toLowerCase();
      final length = file.lengthSync() ?? await file.length();
      if (!_mediaTypes.containsKey(extension) ||
          length == null ||
          length < 1 ||
          length > _maxFileBytes) {
        setState(
          () => error = 'Elige PDF, PNG, JPG, DOCX o XLSX de hasta 10 MB.',
        );
        return;
      }
      setState(() {
        selected = file;
        error = null;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo seleccionar el archivo.');
    }
  }

  Future<void> _add() async {
    final file = selected;
    if (file == null || description.text.trim().isEmpty) {
      setState(() => error = 'Selecciona un archivo y escribe su descripción.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty || bytes.length > _maxFileBytes) {
        throw const FormatException('Tamaño inválido');
      }
      final extension = file.name.split('.').last.toLowerCase();
      final added = await widget.client.addEvidenceFile(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
        fileName: file.name,
        mediaType: _mediaTypes[extension]!,
        bytes: bytes,
        description: description.text,
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        files = [...files, added];
        selected = null;
        description.clear();
        changed = true;
        busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error =
              'No se pudo adjuntar el archivo. Revisa el tamaño y la sesión.';
        });
      }
    }
  }

  Future<void> _delete(EvidenceFileRecord file) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.client.deleteEvidenceFile(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
        fileId: file.id,
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        files = files.where((value) => value.id != file.id).toList();
        busy = false;
        changed = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudo eliminar el archivo.';
        });
      }
    }
  }

  Future<void> _download(EvidenceFileRecord file) async {
    bool opened;
    try {
      final uri = widget.client.evidenceFileDownloadUri(file);
      opened = await (widget.openUrl?.call(uri) ?? launchUrl(uri));
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      setState(() => error = 'No se pudo iniciar la descarga.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Archivos de evidencia'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (busy) const LinearProgressIndicator(),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (!busy && files.isEmpty)
              const Text('Esta respuesta aún no tiene archivos.'),
            for (final file in files)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(file.fileName),
                subtitle: Text(
                  '${file.description} · '
                  '${(file.sizeBytes / 1024).toStringAsFixed(1)} KB',
                ),
                trailing: Wrap(
                  children: [
                    IconButton(
                      tooltip: 'Descargar archivo',
                      onPressed: busy ? null : () => _download(file),
                      icon: const Icon(Icons.download_outlined),
                    ),
                    if (widget.canEdit)
                      IconButton(
                        tooltip: 'Eliminar archivo',
                        onPressed: busy ? null : () => _delete(file),
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ),
            if (widget.canEdit) ...[
              OutlinedButton.icon(
                onPressed: busy ? null : _pick,
                icon: const Icon(Icons.attach_file),
                label: const Text('Seleccionar archivo'),
              ),
              if (selected != null) Text(selected!.name),
              const Text('PDF, PNG, JPG, DOCX o XLSX · máximo 10 MB'),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: busy ? null : _add,
                icon: const Icon(Icons.upload_file),
                label: const Text('Adjuntar archivo'),
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context, changed),
        child: const Text('Cerrar'),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'evaluation_client.dart';

class EvidenceLinksDialog extends StatefulWidget {
  const EvidenceLinksDialog({
    required this.evaluationId,
    required this.itemId,
    required this.client,
    required this.canEdit,
    required this.csrfToken,
    this.openUrl,
    super.key,
  });

  final int evaluationId;
  final int itemId;
  final EvaluationClient client;
  final bool canEdit;
  final String csrfToken;
  final Future<bool> Function(Uri)? openUrl;

  @override
  State<EvidenceLinksDialog> createState() => _EvidenceLinksDialogState();
}

class _EvidenceLinksDialogState extends State<EvidenceLinksDialog> {
  final url = TextEditingController();
  final description = TextEditingController();
  List<EvidenceLinkRecord> links = const [];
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
    url.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final loaded = await widget.client.evidenceLinks(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
      );
      if (!mounted) return;
      setState(() {
        links = loaded;
        busy = false;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudieron cargar las evidencias.';
        });
      }
    }
  }

  Future<void> _add() async {
    final address = Uri.tryParse(url.text.trim());
    if (address == null ||
        !const {'http', 'https'}.contains(address.scheme) ||
        address.host.isEmpty ||
        description.text.trim().isEmpty) {
      setState(() => error = 'Escribe un enlace HTTP(S) y una descripción.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final added = await widget.client.addEvidenceLink(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
        url: address.toString(),
        description: description.text,
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        links = [...links, added];
        changed = true;
        busy = false;
      });
      url.clear();
      description.clear();
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudo guardar el enlace de evidencia.';
        });
      }
    }
  }

  Future<void> _delete(EvidenceLinkRecord link) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.client.deleteEvidenceLink(
        evaluationId: widget.evaluationId,
        itemId: widget.itemId,
        evidenceId: link.id,
        csrfToken: widget.csrfToken,
      );
      if (!mounted) return;
      setState(() {
        links = links.where((entry) => entry.id != link.id).toList();
        changed = true;
        busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'No se pudo eliminar la evidencia.';
        });
      }
    }
  }

  Future<void> _open(EvidenceLinkRecord link) async {
    bool opened;
    try {
      opened =
          await (widget.openUrl?.call(link.url) ??
              launchUrl(link.url, mode: LaunchMode.externalApplication));
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      setState(() => error = 'No se pudo abrir el enlace.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Enlaces de evidencia'),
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
            if (!busy && links.isEmpty)
              const Text('Esta respuesta aún no tiene enlaces de evidencia.'),
            for (final link in links)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(link.description),
                subtitle: Text(link.url.toString()),
                trailing: Wrap(
                  children: [
                    IconButton(
                      tooltip: 'Abrir evidencia',
                      onPressed: busy ? null : () => _open(link),
                      icon: const Icon(Icons.open_in_new),
                    ),
                    if (widget.canEdit)
                      IconButton(
                        tooltip: 'Eliminar evidencia',
                        onPressed: busy ? null : () => _delete(link),
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ),
            if (widget.canEdit) ...[
              TextField(
                controller: url,
                decoration: const InputDecoration(labelText: 'Enlace HTTP(S)'),
                keyboardType: TextInputType.url,
              ),
              TextField(
                controller: description,
                decoration: const InputDecoration(
                  labelText: 'Descripción de la evidencia',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: busy ? null : _add,
                icon: const Icon(Icons.add_link),
                label: const Text('Agregar enlace'),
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

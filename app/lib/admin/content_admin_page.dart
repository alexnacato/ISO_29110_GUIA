import 'package:flutter/material.dart';

import '../catalog/catalog.dart';
import '../session/session_client.dart';
import 'content_client.dart';
import 'content_form_dialog.dart';

class ContentAdminPage extends StatefulWidget {
  const ContentAdminPage({
    required this.session,
    required this.catalog,
    this.client,
    super.key,
  });

  final SessionData session;
  final Catalog catalog;
  final ContentClient? client;

  @override
  State<ContentAdminPage> createState() => _ContentAdminPageState();
}

class _ContentAdminPageState extends State<ContentAdminPage> {
  late final ContentClient client = widget.client ?? ContentClient();
  List<Map<String, dynamic>> families = [];
  List<Map<String, dynamic>> parts = [];
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.session.role == 'administrator') _load();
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
      final loadedFamilies = await client.families();
      final loadedParts = await client.parts();
      if (!mounted) return;
      setState(() {
        families = loadedFamilies;
        parts = loadedParts;
        loading = false;
      });
    } catch (failure) {
      if (mounted) {
        setState(() {
          error = '$failure';
          loading = false;
        });
      }
    }
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _save(
    String path,
    Map<String, Object?> data, {
    bool create = false,
  }) async {
    setState(() => saving = true);
    try {
      if (create) {
        await client.create(path, data, widget.session.csrfToken);
      } else {
        await client.update(path, data, widget.session.csrfToken);
      }
      await _load();
      _notice('Contenido guardado. Vuelve al catálogo para ver los cambios.');
    } catch (failure) {
      _notice('$failure');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _delete(String path, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar contenido'),
        content: Text(
          '¿Eliminar $label? Si ya se usó en evaluaciones, desactívalo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => saving = true);
    try {
      await client.delete(path, widget.session.csrfToken);
      await _load();
      _notice('Contenido eliminado.');
    } catch (failure) {
      _notice('$failure');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _family([Map<String, dynamic>? current]) async {
    final draft = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => ContentFormDialog(
        title: current == null ? 'Crear familia' : 'Editar familia',
        fields: const [
          ContentField('name', 'Nombre de la familia'),
          ContentField('description', 'Descripción', lines: 3),
        ],
        initial: current ?? const {},
      ),
    );
    if (draft == null || !mounted) return;
    await _save(
      current == null
          ? '/api/content/families'
          : '/api/content/families/${current['id']}',
      draft,
      create: current == null,
    );
  }

  Future<void> _part({
    Map<String, dynamic>? current,
    CatalogPart? bundled,
  }) async {
    final details = bundled?.details;
    final initial =
        current ??
        <String, Object?>{
          'familyId': 1,
          if (bundled != null) ...{
            'code': bundled.code,
            'title': bundled.title,
            'group': bundled.group,
          },
          if (details != null) ...{
            'edition': details.edition,
            'introduction': details.introduction,
            'purpose': details.purpose,
            'audience': details.audience,
            'profiles': details.profiles,
            'content': details.content,
            'relationships': details.relationships,
            'citation': details.citation,
            'sourceUrl': details.sourceUrl.toString(),
            'consultedOn': details.consultedOn,
            'access': details.access.name,
          },
        };
    final familyChoices = {
      for (final family in families)
        '${family['id']}': family['name'] as String,
    };
    final draft = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => ContentFormDialog(
        title: current == null
            ? 'Agregar norma o ficha'
            : 'Editar norma o ficha',
        initial: initial,
        fields: [
          ContentField('familyId', 'Familia', choices: familyChoices),
          const ContentField('code', 'Código'),
          const ContentField('title', 'Título'),
          const ContentField('group', 'Grupo'),
          const ContentField('edition', 'Edición'),
          const ContentField('introduction', 'Introducción', lines: 3),
          const ContentField('purpose', 'Propósito', lines: 3),
          const ContentField('audience', 'Público objetivo', lines: 2),
          const ContentField('profiles', 'Perfiles', lines: 2),
          const ContentField('content', 'Contenido', lines: 4),
          const ContentField('relationships', 'Relaciones', lines: 3),
          const ContentField('citation', 'Cita bibliográfica', lines: 2),
          const ContentField('sourceUrl', 'URL HTTPS de la fuente'),
          const ContentField(
            'consultedOn',
            'Fecha real de consulta (AAAA-MM-DD)',
          ),
          const ContentField(
            'access',
            'Tipo de acceso',
            choices: {
              'free': 'Libre',
              'paid': 'Pago',
              'institutional': 'Institucional',
            },
          ),
        ],
      ),
    );
    if (draft == null || !mounted) return;
    await _save(
      current == null
          ? '/api/content/parts'
          : '/api/content/parts/${current['id']}',
      draft,
      create: current == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.session.role != 'administrator') {
      return const Scaffold(
        body: Center(child: Text('Acceso reservado al administrador.')),
      );
    }
    final byCode = {for (final part in parts) part['code'] as String: part};
    final bundled = widget.catalog.parts
        .where((part) => !byCode.containsKey(part.code))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración de contenido'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: saving ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: _load, child: const Text('Reintentar')),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Familias', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: saving ? null : () => _family(),
                  icon: const Icon(Icons.add),
                  label: const Text('Crear familia'),
                ),
                for (final family in families)
                  Card(
                    child: ListTile(
                      title: Text(family['name'] as String),
                      subtitle: Text(
                        '${family['description']} · ${family['active'] == true ? 'Activa' : 'Desactivada'}',
                      ),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: 'Editar familia',
                            onPressed: saving ? null : () => _family(family),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          if (family['id'] != 1)
                            IconButton(
                              tooltip: 'Eliminar familia',
                              onPressed: saving
                                  ? null
                                  : () => _delete(
                                      '/api/content/families/${family['id']}',
                                      '${family['name']}',
                                    ),
                              icon: const Icon(Icons.delete_outline),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Normas y fichas',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Text(
                  'Las fichas incluidas con la aplicación pueden editarse. Las nuevas se guardan en el servicio.',
                ),
                TextButton.icon(
                  onPressed: saving ? null : () => _part(),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar norma'),
                ),
                for (final part in parts)
                  Card(
                    child: ListTile(
                      title: Text('${part['code']} · ${part['title']}'),
                      subtitle: Text(
                        '${families.where((f) => f['id'] == part['familyId']).map((f) => f['name']).firstOrNull ?? 'Familia desconocida'} · ${part['active'] == true ? 'Activa' : 'Desactivada'}',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => PartStructurePage(
                            session: widget.session,
                            part: part,
                            client: client,
                          ),
                        ),
                      ),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: 'Editar norma',
                            onPressed: saving
                                ? null
                                : () => _part(current: part),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Eliminar norma',
                            onPressed: saving
                                ? null
                                : () => _delete(
                                    '/api/content/parts/${part['id']}',
                                    '${part['code']}',
                                  ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final part in bundled)
                  Card(
                    child: ListTile(
                      title: Text('${part.displayCode} · ${part.title}'),
                      subtitle: const Text('Incluida con la aplicación'),
                      trailing: IconButton(
                        tooltip: 'Editar ficha incluida',
                        onPressed: saving ? null : () => _part(bundled: part),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class PartStructurePage extends StatefulWidget {
  const PartStructurePage({
    required this.session,
    required this.part,
    required this.client,
    super.key,
  });
  final SessionData session;
  final Map<String, dynamic> part;
  final ContentClient client;

  @override
  State<PartStructurePage> createState() => _PartStructurePageState();
}

class _PartStructurePageState extends State<PartStructurePage> {
  List<Map<String, dynamic>> sections = [];
  final Map<int, List<Map<String, dynamic>>> items = {};
  bool loading = true;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.session.role == 'administrator') _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final loaded = await widget.client.sections(widget.part['id'] as int);
      final loadedItems = <int, List<Map<String, dynamic>>>{};
      for (final section in loaded) {
        final id = section['id'] as int;
        loadedItems[id] = await widget.client.items(id);
      }
      if (mounted) {
        setState(() {
          sections = loaded;
          items
            ..clear()
            ..addAll(loadedItems);
          loading = false;
        });
      }
    } catch (failure) {
      if (mounted) {
        setState(() {
          error = '$failure';
          loading = false;
        });
      }
    }
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _write(
    String path,
    Map<String, Object?> data, {
    required bool create,
  }) async {
    setState(() => saving = true);
    try {
      if (create) {
        await widget.client.create(path, data, widget.session.csrfToken);
      } else {
        await widget.client.update(path, data, widget.session.csrfToken);
      }
      await _load();
      _notice('Contenido guardado. Publica el checklist cuando esté revisado.');
    } catch (failure) {
      _notice('$failure');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _remove(String path, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar'),
        content: Text('¿Eliminar $label? Si tiene respuestas, desactívalo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => saving = true);
    try {
      await widget.client.delete(path, widget.session.csrfToken);
      await _load();
      _notice('Contenido eliminado.');
    } catch (failure) {
      _notice('$failure');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _section([Map<String, dynamic>? current]) async {
    final draft = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => ContentFormDialog(
        title: current == null ? 'Crear apartado' : 'Editar apartado',
        initial: current ?? const {'sortOrder': 0},
        fields: const [
          ContentField('code', 'Código'),
          ContentField('name', 'Nombre'),
          ContentField('process', 'Proceso'),
          ContentField('sortOrder', 'Orden'),
        ],
      ),
    );
    if (draft == null || !mounted) return;
    await _write(
      current == null
          ? '/api/content/parts/${widget.part['id']}/sections'
          : '/api/content/sections/${current['id']}',
      draft,
      create: current == null,
    );
  }

  Future<void> _item(int sectionId, [Map<String, dynamic>? current]) async {
    final draft = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => ContentFormDialog(
        title: current == null ? 'Crear ítem' : 'Editar ítem',
        initial: current ?? const {},
        fields: const [
          ContentField('code', 'Código'),
          ContentField('question', 'Pregunta', lines: 3),
          ContentField('expectedEvidence', 'Evidencia esperada', lines: 3),
          ContentField('responsibleRole', 'Rol responsable'),
          ContentField('source', 'Fuente'),
        ],
      ),
    );
    if (draft == null || !mounted) return;
    await _write(
      current == null
          ? '/api/content/sections/$sectionId/items'
          : '/api/content/items/${current['id']}',
      draft,
      create: current == null,
    );
  }

  Future<void> _publish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publicar checklist'),
        content: const Text(
          'Se creará una nueva versión para futuras evaluaciones. Las evaluaciones anteriores conservarán la suya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Publicar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => saving = true);
    try {
      final id = await widget.client.publish(
        widget.part['id'] as int,
        widget.session.csrfToken,
      );
      _notice('Checklist publicado. Versión $id.');
    } catch (failure) {
      _notice('$failure');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.session.role != 'administrator') {
      return const Scaffold(
        body: Center(child: Text('Acceso reservado al administrador.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Checklist · ${widget.part['code']}'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: saving ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: _load, child: const Text('Reintentar')),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Organiza los apartados y sus ítems. Publica una versión cuando el checklist esté listo para evaluación.',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: saving ? null : () => _section(),
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar apartado'),
                    ),
                    FilledButton.icon(
                      onPressed: saving ? null : _publish,
                      icon: const Icon(Icons.publish_outlined),
                      label: const Text('Publicar checklist'),
                    ),
                  ],
                ),
                for (final section in sections)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            title: Text(
                              '${section['code']} · ${section['name']}',
                            ),
                            subtitle: Text(
                              '${section['process']} · ${section['active'] == true ? 'Activo' : 'Desactivado'}',
                            ),
                            trailing: Wrap(
                              children: [
                                IconButton(
                                  tooltip: 'Editar apartado',
                                  onPressed: saving
                                      ? null
                                      : () => _section(section),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar apartado',
                                  onPressed: saving
                                      ? null
                                      : () => _remove(
                                          '/api/content/sections/${section['id']}',
                                          '${section['code']}',
                                        ),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ),
                          for (final item
                              in items[section['id']] ??
                                  const <Map<String, dynamic>>[])
                            ListTile(
                              contentPadding: const EdgeInsets.only(left: 24),
                              title: Text(
                                '${item['code']} · ${item['question']}',
                              ),
                              subtitle: Text(
                                item['active'] == true
                                    ? 'Activo'
                                    : 'Desactivado',
                              ),
                              trailing: Wrap(
                                children: [
                                  IconButton(
                                    tooltip: 'Editar ítem',
                                    onPressed: saving
                                        ? null
                                        : () =>
                                              _item(section['id'] as int, item),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar ítem',
                                    onPressed: saving
                                        ? null
                                        : () => _remove(
                                            '/api/content/items/${item['id']}',
                                            '${item['code']}',
                                          ),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          TextButton.icon(
                            onPressed: saving
                                ? null
                                : () => _item(section['id'] as int),
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar ítem'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

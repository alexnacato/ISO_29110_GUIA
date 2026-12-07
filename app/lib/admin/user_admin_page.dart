import 'package:flutter/material.dart';

import '../session/session_client.dart';
import '../catalog/catalog.dart';
import 'content_admin_page.dart';
import 'content_client.dart';
import 'user_admin_client.dart';

class UserAdminPage extends StatefulWidget {
  const UserAdminPage({
    required this.session,
    this.client,
    this.catalog,
    this.contentClient,
    super.key,
  });

  final SessionData session;
  final UserAdminClient? client;
  final Catalog? catalog;
  final ContentClient? contentClient;

  @override
  State<UserAdminPage> createState() => _UserAdminPageState();
}

class _UserAdminPageState extends State<UserAdminPage> {
  late final UserAdminClient client = widget.client ?? UserAdminClient();
  List<ManagedUser> users = const [];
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
      final loaded = await client.users();
      if (!mounted) return;
      setState(() {
        users = loaded;
        loading = false;
      });
    } on UserAdminException catch (failure) {
      if (mounted) {
        setState(() {
          error = failure.message;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'No se pudo cargar la lista de usuarios.';
          loading = false;
        });
      }
    }
  }

  Future<void> _create() async {
    final draft = await showDialog<_UserDraft>(
      context: context,
      builder: (_) => const _UserDialog(),
    );
    if (draft == null || !mounted) return;
    setState(() => saving = true);
    try {
      await client.create(
        email: draft.email!,
        displayName: draft.displayName,
        password: draft.password!,
        role: draft.role,
        csrfToken: widget.session.csrfToken,
      );
      if (mounted) await _load();
    } on UserAdminException catch (failure) {
      _notice(failure.message);
    } catch (_) {
      _notice('No se pudo crear el usuario.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _edit(ManagedUser user) async {
    final draft = await showDialog<_UserDraft>(
      context: context,
      builder: (_) => _UserDialog(current: user),
    );
    if (draft == null || !mounted) return;
    setState(() => saving = true);
    try {
      await client.update(
        user: user,
        displayName: draft.displayName,
        role: draft.role,
        active: draft.active,
        csrfToken: widget.session.csrfToken,
      );
      if (mounted) await _load();
    } on UserAdminException catch (failure) {
      _notice(failure.message);
    } catch (_) {
      _notice('No se pudo actualizar el usuario.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _role(String role) => switch (role) {
    'administrator' => 'Administrador',
    'evaluator' => 'Evaluador',
    'consultant' => 'Consultor',
    _ => role,
  };

  @override
  Widget build(BuildContext context) {
    if (widget.session.role != 'administrator') {
      return const Scaffold(
        body: Center(child: Text('Acceso reservado al administrador.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración de usuarios'),
        actions: [
          if (widget.catalog != null)
            IconButton(
              tooltip: 'Administrar contenido',
              icon: const Icon(Icons.library_books_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ContentAdminPage(
                    session: widget.session,
                    catalog: widget.catalog!,
                    client: widget.contentClient,
                  ),
                ),
              ),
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: saving ? null : _create,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Crear usuario'),
                  ),
                ),
                const SizedBox(height: 12),
                if (users.isEmpty) const Text('No hay usuarios registrados.'),
                for (final user in users)
                  Card(
                    child: ListTile(
                      title: Text(user.displayName),
                      subtitle: Text(
                        '${user.email} · ${_role(user.role)} · '
                        '${user.active ? 'Activo' : 'Desactivado'}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Editar usuario',
                        onPressed: saving ? null : () => _edit(user),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _UserDraft {
  const _UserDraft({
    required this.displayName,
    required this.role,
    required this.active,
    this.email,
    this.password,
  });

  final String? email;
  final String displayName;
  final String? password;
  final String role;
  final bool active;
}

class _UserDialog extends StatefulWidget {
  const _UserDialog({this.current});

  final ManagedUser? current;

  @override
  State<_UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<_UserDialog> {
  late final email = TextEditingController(text: widget.current?.email ?? '');
  late final name = TextEditingController(
    text: widget.current?.displayName ?? '',
  );
  final password = TextEditingController();
  late String role = widget.current?.role ?? 'evaluator';
  late bool active = widget.current?.active ?? true;
  String? error;

  @override
  void dispose() {
    email.dispose();
    name.dispose();
    password.dispose();
    super.dispose();
  }

  void _submit() {
    final address = email.text.trim();
    if (name.text.trim().isEmpty ||
        (widget.current == null &&
            (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address) ||
                password.text.length < 12))) {
      setState(
        () => error = 'Escribe nombre, correo válido y contraseña de al menos 12 caracteres.',
      );
      return;
    }
    Navigator.pop(
      context,
      _UserDraft(
        email: widget.current == null ? address : null,
        displayName: name.text.trim(),
        password: widget.current == null ? password.text : null,
        role: role,
        active: active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.current == null ? 'Crear usuario' : 'Editar usuario'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (widget.current == null)
              TextField(
                controller: email,
                decoration: const InputDecoration(
                  labelText: 'Correo (para iniciar sesión)',
                ),
                keyboardType: TextInputType.emailAddress,
              )
            else
              Text('Cuenta: ${widget.current!.email}'),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            if (widget.current == null)
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña inicial (mínimo 12 caracteres)',
                ),
              ),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: const [
                DropdownMenuItem(
                  value: 'administrator',
                  child: Text('Administrador'),
                ),
                DropdownMenuItem(value: 'evaluator', child: Text('Evaluador')),
                DropdownMenuItem(value: 'consultant', child: Text('Consultor')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => role = value);
              },
            ),
            if (widget.current != null)
              SwitchListTile(
                title: const Text('Cuenta activa'),
                value: active,
                onChanged: (value) => setState(() => active = value),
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
      FilledButton(onPressed: _submit, child: const Text('Guardar')),
    ],
  );
}

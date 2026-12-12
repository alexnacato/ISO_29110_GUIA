import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../session/session_client.dart';

class UserAdminPage extends StatefulWidget {
  const UserAdminPage({
    required this.session,
    this.client,
    this.baseUri,
    super.key,
  });
  final SessionData session;
  final http.Client? client;
  final Uri? baseUri;

  @override
  State<UserAdminPage> createState() => _UserAdminPageState();
}

class _UserAdminPageState extends State<UserAdminPage> {
  late final http.Client client = widget.client ?? http.Client();
  late final Uri uri = (widget.baseUri ?? Uri.base).resolve('/api/users');
  List<Map<String, dynamic>> users = [];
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
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        users = (data['users'] as List).cast<Map<String, dynamic>>();
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'No se pudieron cargar los usuarios.';
          loading = false;
        });
      }
    }
  }

  Future<void> _create() async {
    final draft = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _UserDialog(),
    );
    if (draft == null || !mounted) return;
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
        body: jsonEncode(draft),
      );
      if (response.statusCode != 201) throw StateError('No se pudo crear');
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo crear el usuario. Comprueba los datos o si ya existe.';
        });
      }
    }
  }

  Future<void> _edit(Map<String, dynamic> user) async {
    final draft = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => _EditUserDialog(user: user),
    );
    if (draft == null || !mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await client.patch(
        uri.replace(path: '${uri.path}/${user['id']}'),
        headers: {
          'content-type': 'application/json',
          'x-csrf-token': widget.session.csrfToken,
        },
        body: jsonEncode(draft),
      );
      if (response.statusCode != 200) throw StateError('No se pudo actualizar');
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo actualizar la cuenta. Comprueba los permisos y la sesión.';
        });
      }
    }
  }

  String _role(String value) => switch (value) {
    'administrator' => 'Administrador',
    'evaluator' => 'Evaluador',
    'consultant' => 'Consultor',
    _ => value,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administración de usuarios')),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Usuarios y acceso',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Gestiona las cuentas que acceden a la aplicación.'),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: _create,
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Nuevo usuario'),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 16),
                Text(error!),
                TextButton(onPressed: _load, child: const Text('Reintentar')),
              ],
              const SizedBox(height: 16),
              for (final user in users)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user['displayName'] as String),
                    subtitle: Text(
                      '${user['username']} · ${_role(user['role'] as String)} · ${user['active'] == true ? 'Activo' : 'Inactivo'}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Editar usuario',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _edit(user),
                    ),
                  ),
                ),
            ],
          ),
  );
}

class _EditUserDialog extends StatefulWidget {
  const _EditUserDialog({required this.user});
  final Map<String, dynamic> user;
  @override
  State<_EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<_EditUserDialog> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(
    text: widget.user['displayName'] as String,
  );
  late String role = widget.user['role'] as String;
  late bool active = widget.user['active'] as bool;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Editar ${widget.user['username']}'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Campo obligatorio'
                  : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: const [
                DropdownMenuItem(value: 'evaluator', child: Text('Evaluador')),
                DropdownMenuItem(value: 'consultant', child: Text('Consultor')),
                DropdownMenuItem(
                  value: 'administrator',
                  child: Text('Administrador'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => role = value);
              },
            ),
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
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop(context, {
              'displayName': name.text.trim(),
              'role': role,
              'active': active,
            });
          }
        },
        child: const Text('Guardar cambios'),
      ),
    ],
  );
}

class _UserDialog extends StatefulWidget {
  const _UserDialog();
  @override
  State<_UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<_UserDialog> {
  final form = GlobalKey<FormState>();
  final username = TextEditingController();
  final name = TextEditingController();
  final password = TextEditingController();
  String role = 'evaluator';
  @override
  void dispose() {
    username.dispose();
    name.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nuevo usuario'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: username,
              decoration: const InputDecoration(labelText: 'Usuario'),
              validator: _required,
            ),
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: _required,
            ),
            TextFormField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              validator: _required,
            ),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: const [
                DropdownMenuItem(value: 'evaluator', child: Text('Evaluador')),
                DropdownMenuItem(value: 'consultant', child: Text('Consultor')),
                DropdownMenuItem(
                  value: 'administrator',
                  child: Text('Administrador'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => role = value);
              },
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
          if (form.currentState!.validate()) {
            Navigator.pop(context, {
              'username': username.text.trim(),
              'displayName': name.text.trim(),
              'password': password.text,
              'role': role,
            });
          }
        },
        child: const Text('Crear usuario'),
      ),
    ],
  );
  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obligatorio' : null;
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../design/app_theme.dart';
import '../design/ui.dart';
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
      if (response.statusCode != 201) {
        final message = response.statusCode == 409
            ? 'Ese nombre de usuario ya existe.'
            : 'No se pudo crear la cuenta. Comprueba los datos y permisos.';
        throw StateError(message);
      }
      await _load();
    } catch (failure) {
      if (mounted) {
        setState(() {
          loading = false;
          error = failure is StateError
              ? failure.message
              : 'No se pudo crear el usuario. Comprueba la conexión.';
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

  Future<void> _resetPassword(Map<String, dynamic> user) async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => _ResetPasswordDialog(name: user['displayName'] as String),
    );
    if (password == null || !mounted) return;
    try {
      final response = await client.post(
        uri.replace(path: '${uri.path}/${user['id']}/password'),
        headers: {
          'content-type': 'application/json',
          'x-csrf-token': widget.session.csrfToken,
        },
        body: jsonEncode({'password': password}),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.statusCode == 200
                ? 'Contraseña restablecida. Las sesiones de la cuenta se cerraron.'
                : 'No se pudo restablecer la contraseña. Comprueba la sesión y los permisos.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo restablecer la contraseña. Comprueba la conexión.',
            ),
          ),
        );
      }
    }
  }

  String _role(String value) => switch (value) {
    'administrator' => 'Administrador',
    'evaluator' => 'Evaluador',
    'consultant' => 'Consultor',
    _ => value,
  };

  Widget _usersTable() => TechTable(
    head: const [
      Expanded(flex: 30, child: ColumnLabel('Nombre')),
      Expanded(flex: 24, child: ColumnLabel('Correo / usuario')),
      SizedBox(width: 120, child: ColumnLabel('Rol')),
      SizedBox(width: 100, child: ColumnLabel('Estado')),
      SizedBox(width: 96, child: ColumnLabel('')),
    ],
    rows: [
      for (final user in users)
        TableRowShell(
          child: Row(
            children: [
              Expanded(
                flex: 30,
                child: Text(
                  user['displayName'] as String,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                flex: 24,
                child: Text(
                  user['username'] as String,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              SizedBox(
                width: 120,
                child: Text(
                  _role(user['role'] as String),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              SizedBox(
                width: 100,
                child: user['active'] == true
                    ? const StatusTag(
                        'Activo',
                        tone: TagTone.ok,
                        uppercase: false,
                      )
                    : const StatusTag(
                        'Inactivo',
                        tone: TagTone.neutral,
                        uppercase: false,
                      ),
              ),
              SizedBox(
                width: 96,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Editar usuario',
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => _edit(user),
                    ),
                    IconButton(
                      tooltip: 'Restablecer contraseña',
                      icon: const Icon(Icons.key_outlined, size: 18),
                      onPressed: () => _resetPassword(user),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: 'Acceso y cuentas',
      kicker: 'Usuarios del sistema',
    ),
    body: loading
        ? const LoadingView(message: 'Cargando usuarios')
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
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
                              'Consola administrativa',
                              color: AppTheme.green,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Usuarios y acceso',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gestiona las cuentas que acceden a la aplicación.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _create,
                        icon: const Icon(Icons.person_add_outlined, size: 18),
                        label: const Text('Nuevo usuario'),
                      ),
                    ],
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.danger.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: AppTheme.danger.withValues(alpha: .4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              error!,
                              style: const TextStyle(
                                color: AppTheme.danger,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (users.isEmpty)
                    const SurfacePanel(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      child: Text('Todavía no hay usuarios registrados.'),
                    )
                  else
                    _usersTable(),
                ],
              ),
            ),
          ),
  );
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.name});
  final String name;
  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  @override
  void dispose() {
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Restablecer contraseña: ${widget.name}'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Las sesiones de esta cuenta se cerrarán. Si es tu cuenta, tendrás que volver a iniciar sesión.',
              ),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nueva contraseña',
                  helperText: 'Mínimo 12 caracteres',
                ),
                validator: (value) => value == null || value.length < 12
                    ? 'Introduce al menos 12 caracteres.'
                    : null,
              ),
              TextFormField(
                controller: confirmation,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                ),
                validator: (value) => value != password.text
                    ? 'Las contraseñas no coinciden.'
                    : null,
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
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate())
            Navigator.pop(context, password.text);
        },
        child: const Text('Restablecer'),
      ),
    ],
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
  late final email = TextEditingController(
    text: widget.user['username'] as String,
  );
  late final name = TextEditingController(
    text: widget.user['displayName'] as String,
  );
  late String role = widget.user['role'] as String;
  late bool active = widget.user['active'] as bool;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Editar ${widget.user['username']}'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Correo *'),
                validator: _emailValidator,
              ),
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
                  DropdownMenuItem(
                    value: 'evaluator',
                    child: Text('Evaluador'),
                  ),
                  DropdownMenuItem(
                    value: 'consultant',
                    child: Text('Consultor'),
                  ),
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
              'email': email.text.trim(),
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
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: username,
                decoration: const InputDecoration(labelText: 'Correo *'),
                keyboardType: TextInputType.emailAddress,
                validator: _emailValidator,
              ),
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: _required,
              ),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña *',
                  helperText: 'Mínimo 12 caracteres',
                ),
                validator: (value) => value == null || value.length < 12
                    ? 'La contraseña debe tener al menos 12 caracteres.'
                    : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Rol'),
                items: const [
                  DropdownMenuItem(
                    value: 'evaluator',
                    child: Text('Evaluador'),
                  ),
                  DropdownMenuItem(
                    value: 'consultant',
                    child: Text('Consultor'),
                  ),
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

String? _emailValidator(String? value) =>
    value == null ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
    ? 'Introduce un correo válido.'
    : null;

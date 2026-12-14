import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'auth_store.dart';
import 'request_security.dart';

/// Gestión de usuarios reservada al administrador.
class UserApi {
  UserApi(this.auth) : security = RequestSecurity(auth);

  final AuthStore auth;
  final RequestSecurity security;

  Handler get handler {
    final router = Router()
      ..get('/api/users', _list)
      ..post('/api/users', _create)
      ..post('/api/users/<id>/password', _resetPassword)
      ..patch('/api/users/<id>', _update);
    return router.call;
  }

  Future<Response> _resetPassword(Request request, String id) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final userId = int.tryParse(id);
    final body = await _readObject(request);
    if (userId == null || userId < 1 || body?['password'] is! String) {
      return _json(400, {'error': 'Datos inválidos.'});
    }
    try {
      await auth.resetPassword(
        adminToken: security.token(request)!,
        userId: userId,
        password: body!['password'] as String,
      );
      return _json(200, {'message': 'Contraseña restablecida.'});
    } on ArgumentError {
      return _json(400, {'error': 'Usuario o contraseña inválidos.'});
    } on StateError {
      return _json(403, {'error': 'Sesión de administrador requerida.'});
    }
  }

  Response _list(Request request) {
    final denied = _guard(request);
    if (denied != null) return denied;
    return _json(200, {
      'users': auth
          .listUsers(adminToken: security.token(request)!)
          .map(_userJson)
          .toList(),
    });
  }

  Future<Response> _create(Request request) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final body = await _readObject(request);
    if (body == null ||
        body['username'] is! String ||
        body['displayName'] is! String ||
        body['password'] is! String ||
        body['role'] is! String) {
      return _json(400, {'error': 'Datos de usuario inválidos.'});
    }
    final role = _role(body['role'] as String);
    if (!isValidEmail(body['username'] as String))
      return _json(400, {'error': 'Introduce un correo válido.'});
    if (role == null) return _json(400, {'error': 'Rol inválido.'});
    try {
      final user = await auth.createUser(
        adminToken: security.token(request)!,
        username: body['username'] as String,
        displayName: body['displayName'] as String,
        password: body['password'] as String,
        role: role,
      );
      return _json(201, _userJson(user));
    } on ArgumentError {
      return _json(400, {'error': 'Datos de usuario inválidos.'});
    } on StateError {
      return _json(403, {'error': 'Sesión de administrador requerida.'});
    } on SqliteException {
      return _json(409, {'error': 'El usuario ya existe.'});
    }
  }

  Future<Response> _update(Request request, String id) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final userId = int.tryParse(id);
    if (userId == null || userId < 1) {
      return _json(400, {'error': 'ID inválido.'});
    }
    final body = await _readObject(request);
    if (body == null ||
        body['displayName'] is! String ||
        body['role'] is! String ||
        body['active'] is! bool ||
        (body['email'] != null && body['email'] is! String)) {
      return _json(400, {'error': 'Datos de usuario inválidos.'});
    }
    final role = _role(body['role'] as String);
    if (role == null) return _json(400, {'error': 'Rol inválido.'});
    try {
      final user = auth.updateUser(
        adminToken: security.token(request)!,
        userId: userId,
        displayName: body['displayName'] as String,
        role: role,
        active: body['active'] as bool,
        email: body['email'] as String?,
      );
      return _json(200, _userJson(user));
    } on ArgumentError {
      return _json(400, {'error': 'Usuario o datos inválidos.'});
    } on StateError {
      return _json(409, {
        'error': 'No se puede quitar al administrador actual.',
      });
    } on SqliteException {
      return _json(409, {'error': 'El correo ya está registrado.'});
    }
  }

  Response? _guard(Request request, {bool write = false}) {
    final session = security.session(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (session.user.role != UserRole.administrator) {
      return _json(403, {'error': 'Permiso de administrador requerido.'});
    }
    if (write && !security.validCsrf(request, session)) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    return null;
  }

  UserRole? _role(String name) =>
      UserRole.values.where((role) => role.name == name).firstOrNull;

  Future<Map<String, dynamic>?> _readObject(Request request) async {
    try {
      final value = jsonDecode(await request.readAsString());
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  Map<String, Object> _userJson(UserAccount user) => {
    'id': user.id,
    'username': user.username,
    'displayName': user.displayName,
    'role': user.role.name,
    'active': user.active,
  };

  Response _json(int status, Map<String, Object> body) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  );
}

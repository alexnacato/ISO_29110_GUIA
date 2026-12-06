import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';

/// Rutas de sesión. No se exponen datos de evaluación hasta agregar RBAC.
class SessionApi {
  SessionApi(this.auth, {this.secureCookies = true});

  final AuthStore auth;
  final bool secureCookies;

  Handler get handler {
    final router = Router()
      ..post('/api/login', _login)
      ..get('/api/session', _session)
      ..post('/api/logout', _logout);
    return router.call;
  }

  Future<Response> _login(Request request) async {
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
    } on FormatException {
      return _json(400, {'error': 'Solicitud JSON no válida.'});
    } on TypeError {
      return _json(400, {'error': 'Solicitud JSON no válida.'});
    }
    final username = body['username'];
    final password = body['password'];
    if (username is! String || password is! String) {
      return _json(400, {'error': 'Usuario y contraseña son obligatorios.'});
    }
    final result = await auth.login(username, password);
    if (result == null) {
      return _json(401, {'error': 'Credenciales incorrectas.'});
    }
    return _json(
      200,
      {'user': _userJson(result.user), 'csrfToken': result.csrfToken},
      headers: {'set-cookie': _cookie(result.token, maxAge: 28800)},
    );
  }

  Response _session(Request request) {
    final session = _authenticate(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    return _json(200, {
      'user': _userJson(session.user),
      'csrfToken': session.csrfToken,
    });
  }

  Response _logout(Request request) {
    final token = _sessionToken(request);
    final session = token == null ? null : auth.authenticate(token);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (!_constantTimeEqual(
      request.headers['x-csrf-token'] ?? '',
      session.csrfToken,
    )) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    auth.logout(token!);
    return _json(
      200,
      {'ok': true},
      headers: {'set-cookie': _cookie('', maxAge: 0)},
    );
  }

  ActiveSession? _authenticate(Request request) {
    final token = _sessionToken(request);
    return token == null ? null : auth.authenticate(token);
  }

  String? _sessionToken(Request request) {
    final header = request.headers['cookie'];
    if (header == null) return null;
    for (final cookie in header.split(';')) {
      final separator = cookie.indexOf('=');
      if (separator < 0) continue;
      if (cookie.substring(0, separator).trim() == 'iso29110_session') {
        return cookie.substring(separator + 1).trim();
      }
    }
    return null;
  }

  String _cookie(String value, {required int maxAge}) =>
      'iso29110_session=$value; Path=/api; HttpOnly; SameSite=Strict; '
      'Max-Age=$maxAge${secureCookies ? '; Secure' : ''}';

  Map<String, Object> _userJson(UserAccount user) => {
    'id': user.id,
    'username': user.username,
    'displayName': user.displayName,
    'role': user.role.name,
  };

  Response _json(
    int status,
    Map<String, Object> body, {
    Map<String, String> headers = const {},
  }) => Response(
    status,
    body: jsonEncode(body),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      ...headers,
    },
  );

  bool _constantTimeEqual(String left, String right) {
    final a = utf8.encode(left);
    final b = utf8.encode(right);
    var difference = a.length ^ b.length;
    for (var i = 0; i < a.length || i < b.length; i++) {
      difference |= (i < a.length ? a[i] : 0) ^ (i < b.length ? b[i] : 0);
    }
    return difference == 0;
  }
}

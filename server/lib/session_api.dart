import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'auth_store.dart';
import 'request_security.dart';

/// Rutas de sesión. No se exponen datos de evaluación hasta agregar RBAC.
class SessionApi {
  SessionApi(this.auth, {this.secureCookies = true});

  final AuthStore auth;
  final bool secureCookies;
  late final RequestSecurity security = RequestSecurity(auth);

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
    final email = body['username'];
    final password = body['password'];
    if (email is! String || password is! String || password.isEmpty) {
      return _json(400, {'error': 'Correo y contraseña son obligatorios.'});
    }
    if (!isValidEmail(email)) {
      return _json(400, {'error': 'Escribe un correo válido.'});
    }
    final result = await auth.login(email, password);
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
    final session = security.session(request);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    return _json(200, {
      'user': _userJson(session.user),
      'csrfToken': session.csrfToken,
    });
  }

  Response _logout(Request request) {
    final token = security.token(request);
    final session = token == null ? null : auth.authenticate(token);
    if (session == null) return _json(401, {'error': 'Sesión requerida.'});
    if (!security.validCsrf(request, session)) {
      return _json(403, {'error': 'Token CSRF no válido.'});
    }
    auth.logout(token!);
    return _json(
      200,
      {'ok': true},
      headers: {'set-cookie': _cookie('', maxAge: 0)},
    );
  }

  String _cookie(String value, {required int maxAge}) =>
      'iso29110_session=$value; Path=/; HttpOnly; SameSite=Strict; '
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
}

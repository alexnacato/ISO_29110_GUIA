import 'dart:convert';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/session_api.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('inicia sesión, exige CSRF y revoca la cookie al salir', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'alexander',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final handler = SessionApi(store.auth).handler;

      final login = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/login'),
          body: jsonEncode({
            'username': 'alexander',
            'password': 'clave-de-prueba-segura',
          }),
        ),
      );
      expect(login.statusCode, 200);
      final cookie = login.headers['set-cookie']!;
      expect(cookie, contains('HttpOnly'));
      expect(cookie, contains('Path=/;'));
      expect(cookie, contains('SameSite=Strict'));
      expect(cookie, contains('Secure'));
      final csrf =
          (jsonDecode(await login.readAsString())
                  as Map<String, dynamic>)['csrfToken']
              as String;
      final sessionCookie = cookie.split(';').first;

      final active = await handler(
        Request(
          'GET',
          Uri.parse('http://localhost/api/session'),
          headers: {'cookie': sessionCookie},
        ),
      );
      expect(active.statusCode, 200);

      final denied = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/logout'),
          headers: {'cookie': sessionCookie},
        ),
      );
      expect(denied.statusCode, 403);

      final logout = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/logout'),
          headers: {'cookie': sessionCookie, 'x-csrf-token': csrf},
        ),
      );
      expect(logout.statusCode, 200);
      expect(logout.headers['set-cookie'], contains('Max-Age=0'));

      final expired = await handler(
        Request(
          'GET',
          Uri.parse('http://localhost/api/session'),
          headers: {'cookie': sessionCookie},
        ),
      );
      expect(expired.statusCode, 401);
    } finally {
      store.close();
    }
  });

  test('rechaza credenciales inválidas sin crear sesión', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'alexander',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final handler = SessionApi(store.auth).handler;
      final response = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/login'),
          body: jsonEncode({'username': 'alexander', 'password': 'incorrecta'}),
        ),
      );
      expect(response.statusCode, 401);
      expect(response.headers['set-cookie'], isNull);
    } finally {
      store.close();
    }
  });
}

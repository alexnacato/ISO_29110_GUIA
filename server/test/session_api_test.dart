import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/session_api.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../bin/migrate_user_email.dart' as migrate_user_email;

void main() {
  test('inicia sesión, exige CSRF y revoca la cookie al salir', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'alexander@ejemplo.org',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final handler = SessionApi(store.auth).handler;

      final rejected = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/login'),
          body: jsonEncode({
            'username': 'alexander@ejemplo.org',
            'password': 'incorrecta',
          }),
        ),
      );
      expect(rejected.statusCode, 401);
      expect(rejected.headers['set-cookie'], isNull);

      final login = await handler(
        Request(
          'POST',
          Uri.parse('http://localhost/api/login'),
          body: jsonEncode({
            'username': ' ALEXANDER@EJEMPLO.ORG ',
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

  test(
    'una cuenta antigua solo inicia sesión después de asignarle un correo',
    () async {
      final directory = Directory.systemTemp.createTempSync('iso29110-login-');
      final databasePath = '${directory.path}${Platform.pathSeparator}test.db';
      final store = EvaluationStore.open(databasePath);
      try {
        final account = await store.auth.createInitialAdmin(
          username: 'alexander',
          displayName: 'Alexander',
          password: 'clave-de-prueba-segura',
        );
        final handler = SessionApi(store.auth).handler;
        final response = await handler(
          Request(
            'POST',
            Uri.parse('http://localhost/api/login'),
            body: jsonEncode({
              'username': 'alexander',
              'password': 'clave-de-prueba-segura',
            }),
          ),
        );
        expect(response.statusCode, 400);
        expect(response.headers['set-cookie'], isNull);

        migrate_user_email.main([
          databasePath,
          'alexander',
          'alexander@ejemplo.org',
        ]);
        final migrated = await handler(
          Request(
            'POST',
            Uri.parse('http://localhost/api/login'),
            body: jsonEncode({
              'username': 'alexander@ejemplo.org',
              'password': 'clave-de-prueba-segura',
            }),
          ),
        );
        expect(migrated.statusCode, 200);
        final body = jsonDecode(await migrated.readAsString()) as Map;
        expect(body['user']['id'], account.id);
        expect(body['user']['role'], 'administrator');
      } finally {
        store.close();
        directory.deleteSync(recursive: true);
      }
    },
  );
}

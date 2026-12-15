import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('aplicación compuesta inicia sesión y crea organización', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'admin@ejemplo.org',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final app = createServerApp(store, secureCookies: false);
      final login = await app(
        Request(
          'POST',
          Uri.parse('http://localhost/api/login'),
          body: jsonEncode({
            'username': 'admin@ejemplo.org',
            'password': 'clave-de-prueba-segura',
          }),
        ),
      );
      expect(login.statusCode, 200);
      expect(login.headers['set-cookie'], isNot(contains('Secure')));
      final csrf =
          (jsonDecode(await login.readAsString())
                  as Map<String, dynamic>)['csrfToken']
              as String;
      final cookie = login.headers['set-cookie']!.split(';').first;

      final created = await app(
        Request(
          'POST',
          Uri.parse('http://localhost/api/organizations'),
          headers: {'cookie': cookie, 'x-csrf-token': csrf},
          body: jsonEncode({
            'name': 'Equipo de prueba',
            'peopleCount': 4,
            'targetProfile': 'Básico',
          }),
        ),
      );
      expect(created.statusCode, 201);
      expect(store.getOrganization(1)?.name, 'Equipo de prueba');
    } finally {
      store.close();
    }
  });

  test('sirve Flutter local sin interceptar rutas protegidas de API', () async {
    final directory = Directory.systemTemp.createTempSync('iso29110-web-');
    final store = EvaluationStore.inMemory();
    try {
      File('${directory.path}${Platform.pathSeparator}index.html')
          .writeAsStringSync('<html>Aplicación de prueba</html>');
      final assets = Directory(
        '${directory.path}${Platform.pathSeparator}assets'
        '${Platform.pathSeparator}assets',
      )..createSync(recursive: true);
      File('${assets.path}${Platform.pathSeparator}catalog.json')
          .writeAsStringSync('[]');
      final parts = Directory('${assets.path}${Platform.pathSeparator}parts')
        ..createSync(recursive: true);
      File('${parts.path}${Platform.pathSeparator}index.json')
          .writeAsStringSync('[]');
      final app = createServerApp(store, webRoot: directory.path);
      final page = await app(Request('GET', Uri.parse('http://localhost/')));
      expect(page.statusCode, 200);
      expect(await page.readAsString(), contains('Aplicación de prueba'));
      final api = await app(
        Request('GET', Uri.parse('http://localhost/api/session')),
      );
      expect(api.statusCode, 401);
      final organizations = await app(
        Request('GET', Uri.parse('http://localhost/api/organizations')),
      );
      expect(organizations.statusCode, 401);
      final catalogWithoutSession = await app(
        Request(
          'GET',
          Uri.parse('http://localhost/assets/assets/catalog.json'),
        ),
      );
      expect(catalogWithoutSession.statusCode, 200);
      expect(await catalogWithoutSession.readAsString(), '[]');
      final partsWithoutSession = await app(
        Request('GET', Uri.parse('http://localhost/assets/assets/parts/index.json')),
      );
      expect(partsWithoutSession.statusCode, 200);
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final login = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      final catalogWithSession = await app(
        Request(
          'GET',
          Uri.parse('http://localhost/assets/assets/catalog.json'),
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      expect(catalogWithSession.statusCode, 200);
      expect(await catalogWithSession.readAsString(), '[]');
    } finally {
      store.close();
      directory.deleteSync(recursive: true);
    }
  });
}

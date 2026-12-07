import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/main.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('exige login antes de mostrar catálogo y permite salir', (
    tester,
  ) async {
    final calls = <String>[];
    final httpClient = MockClient((request) async {
      calls.add('${request.method} ${request.url.path}');
      if (request.method == 'GET' && request.url.path == '/api/session') {
        return http.Response('{"error":"Sesión requerida"}', 401);
      }
      if (request.method == 'POST' && request.url.path == '/api/login') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['username'], 'alexander');
        expect(body['password'], 'clave-de-prueba-segura');
        return http.Response(
          jsonEncode({
            'user': {'displayName': 'Alexander', 'role': 'administrator'},
            'csrfToken': 'csrf-de-prueba',
          }),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/api/logout') {
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        return http.Response('{"ok":true}', 200);
      }
      return http.Response('No encontrado', 404);
    });
    final sessionClient = SessionClient(
      client: httpClient,
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MainApp(
        sessionClient: sessionClient,
        catalogLoader: () async => Catalog.fromJson(
          '[{"code":"29110-3-1","title":"Guía de evaluación",'
          '"group":"Evaluación"}]',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Guía de evaluación'), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'alexander');
    await tester.enterText(
      find.byType(TextFormField).last,
      'clave-de-prueba-segura',
    );
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Guía de evaluación'), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(calls, ['GET /api/session', 'POST /api/login', 'POST /api/logout']);
    sessionClient.close();
  });
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/main.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('la biblioteca pública y el acceso funcionan en móvil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = SessionClient(
      client: MockClient(
        (request) async => http.Response('{"error":"Sesión requerida"}', 401),
      ),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MainApp(
        sessionClient: client,
        catalogLoader: () async => Catalog.fromJson(
          '[{"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación"}]',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Iniciar sesión'), findsOneWidget);
    await tester.tap(find.byTooltip('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    client.close();
  });

  testWidgets(
    'permite explorar antes de ingresar y conserva el catálogo al salir',
    (tester) async {
      final calls = <String>[];
      final httpClient = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.method == 'GET' && request.url.path == '/api/session') {
          return http.Response('{"error":"Sesión requerida"}', 401);
        }
        if (request.method == 'POST' && request.url.path == '/api/login') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['username'], 'alexander@ejemplo.org');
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
      expect(find.text('Guía de evaluación'), findsOneWidget);
      await tester.tap(find.byTooltip('Evaluaciones'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Iniciar sesión'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Guía de evaluación'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Iniciar sesión'),
        ),
        findsOneWidget,
      );

      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.first, 'alexander');
      await tester.enterText(fields.last, 'clave-de-prueba-segura');
      await tester.tap(find.widgetWithText(FilledButton, 'Ingresar'));
      await tester.pumpAndSettle();
      expect(find.text('Correo'), findsOneWidget);
      expect(find.text('Escribe un correo válido.'), findsOneWidget);
      expect(calls, ['GET /api/session']);

      await tester.enterText(fields.first, ' alexander@ejemplo.org ');
      await tester.tap(find.widgetWithText(FilledButton, 'Ingresar'));
      await tester.pumpAndSettle();
      expect(find.text('Guía de evaluación'), findsOneWidget);
      expect(find.text('Alexander · Administrador'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Guía de evaluación'), findsOneWidget);
      expect(calls, [
        'GET /api/session',
        'POST /api/login',
        'POST /api/logout',
      ]);
      sessionClient.close();
    },
  );
}

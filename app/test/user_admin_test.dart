import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/admin/user_admin_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('edita y desactiva un usuario con CSRF', (tester) async {
    var active = true;
    var name = 'Ana';
    final client = MockClient((request) async {
      if (request.method == 'PATCH') {
        expect(request.headers['x-csrf-token'], 'token');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        active = body['active'] as bool;
        name = body['displayName'] as String;
        return http.Response('{}', 200);
      }
      return http.Response(
        jsonEncode({
          'users': [
            {
              'id': 2,
              'username': 'ana',
              'displayName': name,
              'role': 'evaluator',
              'active': active,
            },
          ],
        }),
        200,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        home: UserAdminPage(
          session: const SessionData(
            displayName: 'Admin',
            role: 'administrator',
            csrfToken: 'token',
          ),
          client: client,
          baseUri: Uri.parse('http://localhost/'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar usuario'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'ana@ejemplo.org');
    await tester.enterText(find.byType(TextFormField).at(1), 'Ana Pérez');
    await tester.tap(find.byType(SwitchListTile));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.textContaining('Inactivo'), findsOneWidget);
  });
  testWidgets('lista usuarios y crea un evaluador con CSRF', (tester) async {
    var created = false;
    final httpClient = MockClient((request) async {
      if (request.method == 'POST') {
        expect(request.headers['x-csrf-token'], 'token');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['role'], 'evaluator');
        created = true;
        return http.Response('{}', 201);
      }
      return http.Response(
        jsonEncode({
          'users': [
            {
              'id': 1,
              'username': 'admin',
              'displayName': 'Administración',
              'role': 'administrator',
              'active': true,
            },
            if (created)
              {
                'id': 2,
                'username': 'ana',
                'displayName': 'Ana',
                'role': 'evaluator',
                'active': true,
              },
          ],
        }),
        200,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        home: UserAdminPage(
          session: const SessionData(
            displayName: 'Admin',
            role: 'administrator',
            csrfToken: 'token',
          ),
          client: httpClient,
          baseUri: Uri.parse('http://localhost/'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Administración'), findsOneWidget);
    await tester.tap(find.text('Nuevo usuario'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@ejemplo.org');
    await tester.enterText(find.byType(TextFormField).at(1), 'Ana');
    await tester.enterText(find.byType(TextFormField).at(2), 'corta');
    await tester.tap(find.text('Crear usuario'));
    await tester.pumpAndSettle();
    expect(
      find.text('La contraseña debe tener al menos 12 caracteres.'),
      findsOneWidget,
    );
    expect(created, isFalse);
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'clave-segura-de-prueba',
    );
    await tester.tap(find.text('Crear usuario'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(created, isTrue);
  });
}

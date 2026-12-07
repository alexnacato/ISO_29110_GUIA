import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/admin/user_admin_client.dart';
import 'package:iso_29110_guia/admin/user_admin_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  const admin = SessionData(
    displayName: 'Alexander',
    role: 'administrator',
    csrfToken: 'csrf-de-prueba',
  );

  testWidgets('administrador crea y desactiva cuenta usando CSRF', (
    tester,
  ) async {
    final users = <Map<String, Object?>>[
      {
        'id': 1,
        'username': 'admin',
        'displayName': 'Alexander',
        'role': 'administrator',
        'active': true,
      },
    ];
    final client = UserAdminClient(
      client: MockClient((request) async {
        expect(request.url.path, startsWith('/api/users'));
        if (request.method == 'GET') {
          return http.Response(jsonEncode({'users': users}), 200);
        }
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.method == 'POST') {
          expect(body['username'], 'jerson@example.org');
          expect(body['password'], 'clave-inicial-segura');
          final row = <String, Object?>{
            'id': 2,
            'username': body['username'],
            'displayName': body['displayName'],
            'role': body['role'],
            'active': true,
          };
          users.add(row);
          return http.Response(jsonEncode(row), 201);
        }
        if (request.method == 'PATCH') {
          expect(request.url.path, '/api/users/2');
          users[1] = {
            ...users[1],
            'displayName': body['displayName'],
            'role': body['role'],
            'active': body['active'],
          };
          return http.Response(jsonEncode(users[1]), 200);
        }
        return http.Response('No encontrado', 404);
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: UserAdminPage(session: admin, client: client),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Alexander'), findsOneWidget);

    await tester.tap(find.text('Crear usuario'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'jerson@example.org');
    await tester.enterText(find.byType(TextField).at(1), 'Jerson');
    await tester.enterText(
      find.byType(TextField).at(2),
      'clave-inicial-segura',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Jerson'), findsOneWidget);

    await tester.tap(find.byTooltip('Editar usuario').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuenta activa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Desactivado'), findsOneWidget);
    client.close();
  });

  testWidgets('consultor no accede a la administración', (tester) async {
    var called = false;
    final client = UserAdminClient(
      client: MockClient((request) async {
        called = true;
        return http.Response('Prohibido', 403);
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: UserAdminPage(
          session: const SessionData(
            displayName: 'Consultor',
            role: 'consultant',
            csrfToken: '',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Acceso reservado al administrador.'), findsOneWidget);
    expect(called, isFalse);
    client.close();
  });
}

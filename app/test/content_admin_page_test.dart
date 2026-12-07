import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/admin/content_admin_page.dart';
import 'package:iso_29110_guia/admin/content_client.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  const admin = SessionData(
    displayName: 'Alexander',
    role: 'administrator',
    csrfToken: 'csrf-prueba',
  );

  testWidgets('crea una familia mediante la API y actualiza la lista', (
    tester,
  ) async {
    final families = <Map<String, Object?>>[
      {'id': 1, 'name': 'ISO/IEC 29110', 'description': 'Base', 'active': true},
    ];
    final client = ContentClient(
      client: MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/families')) {
          return http.Response(jsonEncode({'families': families}), 200);
        }
        if (request.method == 'GET' && request.url.path.endsWith('/parts')) {
          return http.Response(jsonEncode({'parts': []}), 200);
        }
        expect(request.method, 'POST');
        expect(request.url.path, '/api/content/families');
        expect(request.headers['x-csrf-token'], 'csrf-prueba');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        families.add({'id': 2, ...body});
        return http.Response(jsonEncode(families.last), 201);
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ContentAdminPage(
          session: admin,
          catalog: Catalog.fromJson('[]'),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear familia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'ISO 9001');
    await tester.enterText(find.byType(TextField).at(1), 'Gestión de calidad');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('ISO 9001'), findsOneWidget);
    client.close();
  });

  testWidgets('publica un checklist con el token CSRF', (tester) async {
    var published = false;
    final client = ContentClient(
      client: MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/sections')) {
          return http.Response(
            jsonEncode({
              'sections': [
                {
                  'id': 10,
                  'code': 'GP',
                  'name': 'Gestión',
                  'process': 'GP',
                  'active': true,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'GET' && request.url.path.endsWith('/items')) {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 20,
                  'code': 'GP.1',
                  'question': '¿Plan documentado?',
                  'active': true,
                },
              ],
            }),
            200,
          );
        }
        expect(request.method, 'POST');
        expect(request.url.path, '/api/content/parts/5/publish');
        expect(request.headers['x-csrf-token'], 'csrf-prueba');
        published = true;
        return http.Response(jsonEncode({'checklistVersionId': 7}), 201);
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: PartStructurePage(
          session: admin,
          part: const {'id': 5, 'code': '9001'},
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('¿Plan documentado?'), findsOneWidget);
    await tester.tap(find.text('Publicar checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();
    expect(published, isTrue);
    expect(find.textContaining('Versión 7'), findsOneWidget);
    client.close();
  });
}

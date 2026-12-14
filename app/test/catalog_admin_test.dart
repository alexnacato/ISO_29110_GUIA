import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/admin/catalog_admin_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('crea un ítem del Perfil Básico solo con roles explícitos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    var posted = false;
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        expect(request.headers['x-csrf-token'], 'token');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['partCode'], '29110-5-1-2');
        expect(body['version'], startsWith('preliminar-admin-'));
        expect((body['items'] as List).single['section'], 'Planificación');
        expect((body['items'] as List).single['responsibleRole'], 'GP');
        expect(
          (body['items'] as List).single['sourceUrl'],
          'https://www.iso.org/standard/82669.html',
        );
        posted = true;
        return http.Response('{"id":44,"reviewStatus":"preliminary"}', 201);
      }
      return http.Response('{"versions":[]}', 200);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogAdminPage(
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
    await tester.tap(find.text('Añadir norma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar versión'));
    await tester.pumpAndSettle();
    expect(find.text('Este campo es obligatorio.'), findsWidgets);
    expect(posted, isFalse);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '29110-5-1-2');
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), '99-1');
    await tester.enterText(fields.at(2), 'Planificación');
    await tester.enterText(fields.at(3), '¿Existe un plan?');
    await tester.enterText(fields.at(4), 'Plan aprobado');
    await tester.enterText(fields.at(5), 'Fuente propia');
    await tester.enterText(
      fields.at(6),
      'https://www.iso.org/standard/82669.html',
    );
    await tester.tap(find.text('Guardar versión'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selecciona al menos un rol evaluador para esta pregunta.'),
      findsOneWidget,
    );
    expect(posted, isFalse);
    await tester.ensureVisible(find.text('GP · Gestor del proyecto'));
    await tester.tap(find.text('GP · Gestor del proyecto'));
    await tester.tap(find.text('Guardar versión'));
    await tester.pumpAndSettle();
    expect(posted, isTrue);
    expect(find.text('Versión creada como preliminar.'), findsOneWidget);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}

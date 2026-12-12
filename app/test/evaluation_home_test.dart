import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evaluation_home_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('muestra pendientes reales y crea organización con CSRF', (
    tester,
  ) async {
    final requests = <String>[];
    final httpClient = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (request.url.path == '/api/organizations' && request.method == 'GET') {
        return http.Response('{"organizations":[]}', 200);
      }
      if (request.url.path == '/api/checklists/reviewed') {
        return http.Response('{"checklists":[]}', 200);
      }
      if (request.url.path == '/api/organizations' &&
          request.method == 'POST') {
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        expect(data['peopleCount'], 26);
        expect(data['targetProfile'], 'Básico');
        return http.Response(
          jsonEncode({
            'id': 1,
            'name': 'Equipo de prueba',
            'peopleCount': 26,
            'targetProfile': 'Básico',
          }),
          201,
        );
      }
      return http.Response('No encontrado', 404);
    });
    final client = EvaluationClient(
      client: httpClient,
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHomePage(
          session: const SessionData(
            displayName: 'Alexander',
            role: 'evaluator',
            csrfToken: 'csrf-de-prueba',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Todavía no hay organizaciones registradas.'),
      findsOneWidget,
    );
    expect(find.textContaining('Aún no hay listas disponibles'), findsOneWidget);

    await tester.ensureVisible(find.text('Nueva organización'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nueva organización'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Equipo de prueba',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '26');
    await tester.pump();
    expect(find.textContaining('supera el tamaño de una VSE'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Básico').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Equipo de prueba'), findsOneWidget);
    expect(requests, [
      'GET /api/organizations',
      'GET /api/checklists/reviewed',
      'POST /api/organizations',
    ]);
    client.close();
  });

  testWidgets('consultor no recibe acción de crear organización', (
    tester,
  ) async {
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/organizations') {
        return http.Response('{"organizations":[]}', 200);
      }
      return http.Response('{"checklists":[]}', 200);
    });
    final client = EvaluationClient(
      client: httpClient,
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHomePage(
          session: const SessionData(
            displayName: 'Consultor',
            role: 'consultant',
            csrfToken: 'csrf-de-prueba',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nueva organización'), findsNothing);
    client.close();
  });

  testWidgets('abre el tablero de la organización seleccionada', (
    tester,
  ) async {
    final paths = <String>[];
    final httpClient = MockClient((request) async {
      paths.add(request.url.path);
      switch (request.url.path) {
        case '/api/organizations':
          return http.Response(
            '{"organizations":[{"id":7,"name":"Equipo de prueba",'
            '"peopleCount":4,"targetProfile":"Básico"}]}',
            200,
          );
        case '/api/checklists/reviewed':
          return http.Response('{"checklists":[]}', 200);
        case '/api/organizations/7/evaluations':
          return http.Response('{"evaluations":[]}', 200);
        case '/api/organizations/7/score':
          return http.Response(
            '{"organizationId":7,"averagePercent":null,'
            '"includedNorms":0,"gaps":0,"latest":[],"states":{},'
            '"notice":"Rangos académicos de la actividad."}',
            200,
          );
      }
      return http.Response('No encontrado', 404);
    });
    final client = EvaluationClient(
      client: httpClient,
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHomePage(
          session: const SessionData(
            displayName: 'Alexander',
            role: 'evaluator',
            csrfToken: 'csrf-de-prueba',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver tablero'));
    await tester.pumpAndSettle();

    expect(paths, contains('/api/organizations/7/score'));
    expect(find.text('Equipo de prueba'), findsWidgets);
    expect(find.text('Sin resultados evaluados'), findsOneWidget);
    client.close();
  });
}

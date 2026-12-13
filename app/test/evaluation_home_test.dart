import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evaluation_home_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets(
    'distingue versiones y muestra evaluador y porcentaje del historial',
    (tester) async {
      final client = EvaluationClient(
        baseUri: Uri.parse('http://localhost/'),
        client: MockClient((request) async {
          if (request.url.path == '/api/organizations') {
            return http.Response(
              '{"organizations":[{"id":1,"name":"Equipo","peopleCount":4,"targetProfile":"Básico"}]}',
              200,
            );
          }
          if (request.url.path == '/api/checklists/reviewed') {
            return http.Response(
              '{"checklists":[{"id":1,"partCode":"29110-3-1","version":"equipo-2026","itemCount":6,"preferred":true},{"id":2,"partCode":"29110-3-1","version":"preliminar-2026","itemCount":6,"preferred":false}]}',
              200,
            );
          }
          if (request.url.path == '/api/organizations/1/evaluations') {
            return http.Response(
              '{"evaluations":[{"id":7,"partCode":"29110-3-1","status":"finalized","listVersion":"equipo-2026","scorePercent":75.0,"evaluator":"Ana","createdAt":"2026-12-06T12:00:00Z"}]}',
              200,
            );
          }
          return http.Response('No encontrado', 404);
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: EvaluationHomePage(
            session: const SessionData(
              displayName: 'Evaluador',
              role: 'evaluator',
              csrfToken: 'csrf',
            ),
            client: client,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Opción sugerida'), findsOneWidget);
      expect(find.textContaining('Alternativa'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('75.0 % · Ana'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.textContaining('75.0 % · Ana'), findsOneWidget);
      client.close();
    },
  );

  testWidgets('continúa una evaluación existente sin crear otra', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var created = false;
    final client = EvaluationClient(
      baseUri: Uri.parse('http://localhost/'),
      client: MockClient((request) async {
        if (request.url.path == '/api/organizations') {
          return http.Response(
            '{"organizations":[{"id":1,"name":"Equipo","peopleCount":4,"targetProfile":"Básico"}]}',
            200,
          );
        }
        if (request.url.path == '/api/checklists/reviewed') {
          return http.Response(
            '{"checklists":[{"id":3,"partCode":"29110-5-1-2","version":"preliminar-1","itemCount":1}]}',
            200,
          );
        }
        if (request.url.path == '/api/organizations/1/evaluations') {
          if (request.method == 'POST') {
            created = true;
          }
          return http.Response(
            '{"evaluations":[{"id":7,"partCode":"29110-5-1-2","status":"in_progress","listVersion":"preliminar-1","createdAt":"2026-12-06T12:00:00Z"}]}',
            200,
          );
        }
        if (request.url.path == '/api/evaluations/7/items') {
          return http.Response('{"items":[]}', 200);
        }
        if (request.url.path == '/api/evaluations/7/answers') {
          return http.Response('{"answers":[]}', 200);
        }
        if (request.url.path == '/api/evaluations/7/score') {
          return http.Response(
            '{"score":{"percent":0,"state":"notStarted","pending":0,"gaps":0,"missingEvidence":0},"notice":""}',
            200,
          );
        }
        return http.Response('No encontrado', 404);
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHomePage(
          session: const SessionData(
            displayName: 'Evaluador',
            role: 'evaluator',
            csrfToken: 'csrf',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Continuar'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('ISO/IEC 29110-5-1-2'), findsOneWidget);
    expect(created, isFalse);
    client.close();
  });

  testWidgets('permite encontrar una norma por su código', (tester) async {
    final client = EvaluationClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/organizations') {
          return http.Response('{"organizations":[]}', 200);
        }
        return http.Response(
          '{"checklists":['
          '{"id":1,"partCode":"29110-5-1-2","version":"preliminar-1","itemCount":47},'
          '{"id":2,"partCode":"29110-5-4","version":"preliminar-1","itemCount":10}]}',
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHomePage(
          session: const SessionData(
            displayName: 'Evaluador',
            role: 'evaluator',
            csrfToken: 'csrf',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Buscar una norma'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(find.byType(TextField), '5-4');
    await tester.pumpAndSettle();
    expect(find.text('ISO/IEC 29110-5-4'), findsOneWidget);
    expect(find.text('ISO/IEC 29110-5-1-2'), findsNothing);
    client.close();
  });

  testWidgets('continúa con la norma elegida al crear una organización', (
    tester,
  ) async {
    var started = false;
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/organizations' && request.method == 'GET') {
        return http.Response('{"organizations":[]}', 200);
      }
      if (request.url.path == '/api/checklists/reviewed') {
        return http.Response(
          '{"checklists":[{"id":3,"partCode":"29110-5-1-2","version":"preliminar-1","itemCount":1}]}',
          200,
        );
      }
      if (request.url.path == '/api/organizations' &&
          request.method == 'POST') {
        return http.Response(
          '{"id":1,"name":"Equipo","peopleCount":4,"targetProfile":"Básico"}',
          201,
        );
      }
      if (request.url.path == '/api/organizations/1/evaluations' &&
          request.method == 'POST') {
        started = true;
        return http.Response(
          '{"id":7,"partCode":"29110-5-1-2","status":"in_progress","listVersion":"preliminar-1","createdAt":"2026-12-06T12:00:00Z"}',
          201,
        );
      }
      if (request.url.path == '/api/evaluations/7/items') {
        return http.Response('{"items":[]}', 200);
      }
      if (request.url.path == '/api/evaluations/7/answers') {
        return http.Response('{"answers":[]}', 200);
      }
      if (request.url.path == '/api/evaluations/7/score') {
        return http.Response(
          '{"score":{"percent":0,"state":"notStarted","pending":0,"gaps":0,"missingEvidence":0},"notice":""}',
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
            csrfToken: 'csrf',
          ),
          client: client,
          partCodeToEvaluate: '29110-5-1-2',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nueva organización'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Nueva organización'));
    await tester.tap(find.text('Nueva organización'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Equipo');
    await tester.enterText(find.byType(TextFormField).at(1), '4');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Básico').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(started, isTrue);
    expect(find.text('ISO/IEC 29110-5-1-2'), findsOneWidget);
    client.close();
  });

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
    expect(
      find.textContaining('Aún no hay listas disponibles'),
      findsOneWidget,
    );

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

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/dashboard/process_score_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('registra y muestra una acción para una brecha NC', (
    tester,
  ) async {
    final requests = <String>[];
    final client = EvaluationClient(
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.url.path.endsWith('/score')) {
          return http.Response(jsonEncode(_score), 200);
        }
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'gaps': [_gap],
            }),
            200,
          );
        }
        expect(request.method, 'PUT');
        expect(request.headers['x-csrf-token'], 'csrf-prueba');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['description'], 'Completar las pruebas pendientes');
        expect(body['owner'], 'Alexander');
        expect(body['dueAt'], '2026-12-15');
        return http.Response(
          jsonEncode({
            ..._gap,
            'action': {
              'description': body['description'],
              'owner': body['owner'],
              'dueAt': body['dueAt'],
              'updatedBy': 'Alexander',
              'updatedAt': '2026-12-06T12:00:00Z',
            },
          }),
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProcessScorePage(
          evaluationId: 11,
          partCode: '29110-5-1-2',
          session: const SessionData(
            displayName: 'Alexander',
            role: 'evaluator',
            csrfToken: 'csrf-prueba',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('IS-01 · NC'), findsOneWidget);
    expect(find.textContaining('Faltan resultados de prueba'), findsOneWidget);
    await tester.tap(find.text('Definir acción'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Completar las pruebas pendientes',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Alexander');
    await tester.enterText(find.byType(TextFormField).at(2), '2026-12-15');
    await tester.tap(find.text('Guardar acción'));
    await tester.pumpAndSettle();

    expect(requests, contains('PUT /api/evaluations/11/improvements/3'));
    expect(find.text('Completar las pruebas pendientes'), findsOneWidget);
    client.close();
  });

  testWidgets('consultor puede ver la brecha sin editar su acción', (
    tester,
  ) async {
    final client = EvaluationClient(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode(
            request.url.path.endsWith('/score')
                ? _score
                : {
                    'gaps': [_gap],
                  },
          ),
          200,
        ),
      ),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProcessScorePage(
          evaluationId: 11,
          partCode: '29110-5-1-2',
          session: const SessionData(
            displayName: 'Consultor',
            role: 'consultant',
            csrfToken: 'csrf-prueba',
          ),
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('IS-01 · NC'), findsOneWidget);
    expect(find.text('Definir acción'), findsNothing);
    client.close();
  });
}

const _score = {
  'evaluationId': 11,
  'partCode': '29110-5-1-2',
  'score': {
    'percent': 0,
    'state': 'starting',
    'pending': 0,
    'gaps': 1,
    'missingEvidence': 0,
  },
  'processes': <String, Object>{},
  'notice': 'Rangos académicos de la actividad.',
};

const _gap = {
  'itemId': 3,
  'code': 'IS-01',
  'process': 'IS',
  'question': '¿Se completaron las pruebas?',
  'expectedEvidence': 'Resultados',
  'value': 'NC',
  'observation': 'Faltan resultados de prueba',
  'responsible': 'Alexander',
  'action': null,
};

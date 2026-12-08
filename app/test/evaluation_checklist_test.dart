import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_checklist_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('finaliza con confirmación y deja la lista en solo lectura', (
    tester,
  ) async {
    var finalizeCalls = 0;
    final client = EvaluationClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/evaluations/8/items') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 10,
                  'code': 'GP.1',
                  'process': 'GP',
                  'question': '¿Hay plan?',
                  'expectedEvidence': 'Plan',
                  'responsibleRole': 'Gestor',
                  'source': 'Fuente de prueba',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/evaluations/8/answers') {
          return http.Response('{"answers":[]}', 200);
        }
        if (request.url.path == '/api/evaluations/8/score') {
          return http.Response(
            jsonEncode({
              'score': {
                'percent': 0,
                'state': 'notStarted',
                'pending': 1,
                'gaps': 0,
                'missingEvidence': 0,
              },
              'notice': 'Aviso de prueba',
            }),
            200,
          );
        }
        expect(request.url.path, '/api/evaluations/8/finalize');
        expect(request.method, 'POST');
        expect(request.headers['x-csrf-token'], 'csrf-prueba');
        finalizeCalls++;
        return http.Response(
          jsonEncode({
            'id': 8,
            'partCode': '29110-5-1-2',
            'status': 'finalized',
            'createdAt': '2026-12-07T12:00:00Z',
          }),
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationChecklistPage(
          evaluation: EvaluationRecord(
            id: 8,
            partCode: '29110-5-1-2',
            status: 'in_progress',
            createdAt: DateTime.utc(2026, 12, 7),
          ),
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
    await tester.tap(find.text('Finalizar evaluación'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 ítem sin responder'), findsOneWidget);
    expect(finalizeCalls, 0);
    await tester.tap(find.text('Finalizar'));
    await tester.pumpAndSettle();
    expect(finalizeCalls, 1);
    expect(find.textContaining('solo lectura'), findsOneWidget);
    expect(find.text('Cumple'), findsNothing);
    client.close();
  });

  testWidgets('registra C con evidencia y actualiza el estado', (tester) async {
    var saved = false;
    String? savedEvidence;
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/evaluations/1/items') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 7,
                'code': 'GP.1',
                'process': 'GP',
                'question': '¿Existe un plan?',
                'expectedEvidence': 'Plan de proyecto',
                'responsibleRole': 'Gestor de proyecto',
                'source': 'Fuente revisada de prueba',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path == '/api/evaluations/1/answers' &&
          request.method == 'GET') {
        return http.Response('{"answers":[]}', 200);
      }
      if (request.url.path == '/api/evaluations/1/score') {
        return http.Response(
          jsonEncode({
            'score': {
              'percent': saved ? 100 : 0,
              'state': saved
                  ? savedEvidence == null
                        ? 'nearlyCompliant'
                        : 'compliant'
                  : 'notStarted',
              'pending': saved ? 0 : 1,
              'gaps': 0,
              'missingEvidence': saved && savedEvidence == null ? 1 : 0,
            },
            'notice': 'Convención académica de prueba.',
          }),
          200,
        );
      }
      if (request.url.path == '/api/evaluations/1/answers/7' &&
          request.method == 'PUT') {
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['value'], 'C');
        expect(body['responsible'], 'Alexander');
        saved = true;
        savedEvidence = body['evidenceUrl'] as String?;
        return http.Response(
          jsonEncode({
            'itemId': 7,
            'value': 'C',
            'responsible': 'Alexander',
            'observation': '',
            'observedAt': '2026-12-06T12:00:00Z',
            'evidenceUrl': savedEvidence,
            'naReason': null,
          }),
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
        home: EvaluationChecklistPage(
          evaluation: EvaluationRecord(
            id: 1,
            partCode: '29110-5-1-2',
            status: 'in_progress',
            createdAt: DateTime.utc(2026, 12, 6),
          ),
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
    expect(find.text('¿Existe un plan?'), findsOneWidget);
    expect(find.text('Rol responsable: Gestor de proyecto'), findsOneWidget);
    expect(find.text('0.0 % · No iniciado'), findsOneWidget);

    await tester.tap(find.text('Cumple'));
    await tester.pumpAndSettle();
    expect(find.text('100.0 % · Casi conforme'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('Editar detalles y evidencia'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'https://example.org/plan',
    );
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    expect(find.text('100.0 % · Conforme'), findsOneWidget);
    expect(find.text('Respuesta: C'), findsOneWidget);
    client.close();
  });
}

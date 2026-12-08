import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evaluation_history_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('ordena y compara dos evaluaciones guardadas', (tester) async {
    final client = EvaluationClient(
      client: MockClient((request) async {
        final id = int.parse(request.url.pathSegments[2]);
        if (request.url.pathSegments.length == 3) {
          return http.Response(
            jsonEncode({
              'id': id,
              'organizationId': 3,
              'partCode': '29110-5-1-2',
              'evaluator': id == 2 ? 'Alexander' : 'Jerson',
              'createdAt': '2026-12-0${id + 4}T12:00:00Z',
              'status': 'finalized',
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/score')) {
          return http.Response(
            jsonEncode({
              'score': {
                'percent': id == 2 ? 70 : 30,
                'state': id == 2 ? 'progressing' : 'starting',
                'pending': 0,
                'gaps': 1,
                'missingEvidence': 0,
              },
              'notice': 'Convención académica.',
            }),
            200,
          );
        }
        final values = id == 2 ? ['C', 'P'] : ['NC'];
        return http.Response(
          jsonEncode({
            'answers': [
              for (var i = 0; i < values.length; i++)
                {
                  'itemId': i + 1,
                  'value': values[i],
                  'responsible': 'Evaluador',
                  'observation': '',
                  'observedAt': '2026-12-07T12:00:00Z',
                  'evidenceUrl': null,
                  'naReason': null,
                },
            ],
          }),
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationHistoryPage(
          partCode: '29110-5-1-2',
          partLabel: 'ISO/IEC 29110-5-1-2',
          evaluations: [
            EvaluationRecord(
              id: 1,
              partCode: '29110-5-1-2',
              status: 'finalized',
              createdAt: DateTime.utc(2026, 12, 5),
            ),
            EvaluationRecord(
              id: 2,
              partCode: '29110-5-1-2',
              status: 'finalized',
              createdAt: DateTime.utc(2026, 12, 6),
            ),
          ],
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
    expect(find.textContaining('Alexander'), findsOneWidget);
    expect(find.textContaining('Jerson'), findsOneWidget);
    expect(find.text('Cumplimiento: 30.0 % → 70.0 %'), findsOneWidget);
    expect(find.text('Cambio: 40.0 puntos porcentuales'), findsOneWidget);
    expect(find.text('Estado: En inicio → En progreso'), findsOneWidget);
    expect(find.text('NC: 1 → 0'), findsOneWidget);
    client.close();
  });
}

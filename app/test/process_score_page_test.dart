import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/dashboard/process_score_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';

void main() {
  testWidgets('muestra resultados por proceso de la evaluación persistida', (
    tester,
  ) async {
    final paths = <String>[];
    final client = EvaluationClient(
      client: MockClient((request) async {
        paths.add(request.url.path);
        if (request.url.path.endsWith('/improvements')) {
          return http.Response('{"gaps":[]}', 200);
        }
        return http.Response(
          jsonEncode({
            'evaluationId': 11,
            'partCode': '29110-5-1-2',
            'score': {
              'percent': 75,
              'state': 'progressing',
              'pending': 0,
              'gaps': 1,
              'missingEvidence': 0,
            },
            'processes': {
              'GP': {
                'percent': 100,
                'state': 'compliant',
                'pending': 0,
                'gaps': 0,
              },
              'IS': {
                'percent': 50,
                'state': 'progressing',
                'pending': 0,
                'gaps': 1,
              },
            },
            'notice': 'Rangos académicos de la actividad.',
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
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(paths, [
      '/api/evaluations/11/score',
      '/api/evaluations/11/improvements',
    ]);
    expect(find.text('GP'), findsOneWidget);
    expect(find.text('IS'), findsOneWidget);
    expect(find.text('75,0 %'), findsOneWidget);
    expect(find.text('50,0 % · En progreso'), findsOneWidget);
    expect(find.text('Rangos académicos de la actividad.'), findsOneWidget);
    client.close();
  });

  testWidgets(
    'explica un proceso sin respuestas sin fingir cumplimiento cero',
    (tester) async {
      final client = EvaluationClient(
        client: MockClient(
          (request) async => http.Response(
            request.url.path.endsWith('/improvements')
                ? '{"gaps":[]}'
                : jsonEncode({
                    'evaluationId': 11,
                    'partCode': '29110-5-1-2',
                    'score': {
                      'percent': 0,
                      'state': 'notStarted',
                      'pending': 1,
                      'gaps': 0,
                      'missingEvidence': 0,
                    },
                    'processes': {
                      'GP': {
                        'percent': 0,
                        'state': 'notStarted',
                        'pending': 1,
                        'gaps': 0,
                      },
                    },
                    'notice': 'Rangos académicos de la actividad.',
                  }),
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
            client: client,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sin respuestas'), findsWidgets);
      expect(find.text('0,0 %'), findsNothing);
      client.close();
    },
  );
}

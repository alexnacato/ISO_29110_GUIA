import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/dashboard/dashboard_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';

void main() {
  testWidgets('muestra el promedio y las brechas de datos guardados', (
    tester,
  ) async {
    final paths = <String>[];
    final client = EvaluationClient(
      client: MockClient((request) async {
        paths.add(request.url.path);
        if (request.url.path == '/api/evaluations/11/score') {
          return http.Response(
            jsonEncode({
              'evaluationId': 11,
              'partCode': '29110-3-1',
              'score': {
                'percent': 0,
                'state': 'starting',
                'pending': 0,
                'gaps': 1,
                'missingEvidence': 0,
              },
              'processes': {
                'GP': {
                  'percent': 0,
                  'state': 'starting',
                  'pending': 0,
                  'gaps': 1,
                },
              },
              'notice': 'Rangos académicos de la actividad.',
            }),
            200,
          );
        }
        if (request.url.path == '/api/evaluations/11/improvements') {
          return http.Response('{"gaps":[]}', 200);
        }
        return http.Response(
          jsonEncode({
            'organizationId': 7,
            'averagePercent': 50,
            'includedNorms': 2,
            'gaps': 1,
            'states': {'starting': 1, 'compliant': 1},
            'latest': [
              {
                'evaluationId': 11,
                'partCode': '29110-3-1',
                'createdAt': '2026-12-06T12:00:00.000Z',
                'score': {
                  'total': 1,
                  'C': 0,
                  'P': 0,
                  'NC': 1,
                  'NA': 0,
                  'pending': 0,
                  'missingEvidence': 0,
                  'gaps': 1,
                  'percent': 0,
                  'state': 'starting',
                },
              },
              {
                'evaluationId': 12,
                'partCode': '29110-5-3',
                'createdAt': '2026-12-06T12:00:00.000Z',
                'score': {
                  'total': 1,
                  'C': 1,
                  'P': 0,
                  'NC': 0,
                  'NA': 0,
                  'pending': 0,
                  'missingEvidence': 0,
                  'gaps': 0,
                  'percent': 100,
                  'state': 'compliant',
                },
              },
            ],
            'notice': 'Rangos académicos de la actividad.',
          }),
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          organizationId: 7,
          organizationName: 'Equipo de prueba',
          catalogParts: const [
            CatalogPart(
              code: '29110-4-1',
              title: 'Perfil genérico',
              group: 'Perfiles',
            ),
          ],
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(paths, ['/api/organizations/7/score']);
    expect(find.text('Equipo de prueba'), findsOneWidget);
    expect(find.text('50,0 %'), findsOneWidget);
    expect(find.text('2 normas evaluadas · 1 brecha'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No iniciado: 1'), 250);
    expect(find.text('No iniciado: 1'), findsOneWidget);
    expect(find.text('En inicio: 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ISO/IEC 29110-3-1: 0,0 % · En inicio'),
      250,
    );
    expect(find.text('ISO/IEC 29110-3-1: 0,0 % · En inicio'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ISO/IEC 29110-3-1'), 250);
    expect(find.text('ISO/IEC 29110-3-1'), findsOneWidget);
    expect(find.text('Última evaluación: 06/12/2026'), findsWidgets);

    await tester.tap(find.text('ISO/IEC 29110-3-1'));
    await tester.pumpAndSettle();
    expect(paths, contains('/api/evaluations/11/score'));
    expect(paths, contains('/api/evaluations/11/improvements'));
    expect(find.text('GP'), findsOneWidget);
    client.close();
  });

  testWidgets('no presenta cero por ciento cuando no hay evaluaciones', (
    tester,
  ) async {
    final catalog = await Catalog.load(rootBundle);
    expect(catalog.parts, hasLength(14));
    final client = EvaluationClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'organizationId': 7,
            'averagePercent': null,
            'includedNorms': 0,
            'gaps': 0,
            'states': <String, int>{},
            'latest': [],
            'notice': 'Rangos académicos de la actividad.',
          }),
          200,
        ),
      ),
      baseUri: Uri.parse('http://localhost/'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          organizationId: 7,
          organizationName: 'Equipo vacío',
          catalogParts: catalog.parts,
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados evaluados'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No iniciado: 14'), 250);
    expect(find.text('No iniciado: 14'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Todavía no hay evaluaciones'),
      250,
    );
    expect(find.textContaining('Todavía no hay evaluaciones'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('ISO/IEC 29110-4-1'),
      250,
    );
    expect(find.textContaining('ISO/IEC 29110-4-1'), findsOneWidget);
    expect(find.text('Sin evaluación'), findsWidgets);
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('En inicio').last);
    await tester.pumpAndSettle();
    expect(find.text('No hay partes para este filtro.'), findsOneWidget);
    expect(find.text('0,0 %'), findsNothing);
    client.close();
  });
}

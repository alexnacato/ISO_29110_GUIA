import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/dashboard/dashboard_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';

void main() {
  testWidgets('filtra brechas por norma, proceso y valor', (tester) async {
    tester.view.physicalSize = const Size(1200, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = EvaluationClient(
      baseUri: Uri.parse('http://localhost/'),
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'averagePercent': 20,
            'includedNorms': 2,
            'gaps': 2,
            'latest': [],
            'notice': '',
            'gapDetails': [
              {
                'partCode': '29110-5-1-2',
                'code': 'BAS-01',
                'question': 'Pregunta uno',
                'value': 'NC',
                'responsible': 'Ana',
                'improvementAction': 'Acción uno',
                'process': 'Gestión del proyecto',
              },
              {
                'partCode': '29110-5-4',
                'code': 'AG-01',
                'question': 'Pregunta dos',
                'value': 'P',
                'responsible': 'Luis',
                'improvementAction': 'Acción dos',
                'process': null,
              },
            ],
          }),
          200,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          organizationId: 1,
          organizationName: 'Equipo',
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Pregunta uno'), 300);
    expect(find.text('Pregunta dos'), findsOneWidget);
    final filters = find.byType(DropdownButtonFormField<String>);
    await tester.tap(filters.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('29110-5-1-2').last);
    await tester.pumpAndSettle();
    expect(find.text('Pregunta uno'), findsOneWidget);
    expect(find.text('Pregunta dos'), findsNothing);
    expect(find.text('1 de 2 brechas'), findsOneWidget);
    await tester.tap(filters.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gestión del proyecto').last);
    await tester.pumpAndSettle();
    expect(find.text('Pregunta uno'), findsOneWidget);
    await tester.tap(filters.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P').last);
    await tester.pumpAndSettle();
    expect(find.text('Pregunta uno'), findsNothing);
    expect(
      find.text('No hay brechas que coincidan con los filtros.'),
      findsOneWidget,
    );
    client.close();
  });
  testWidgets('muestra el promedio y las brechas de datos guardados', (
    tester,
  ) async {
    final paths = <String>[];
    final client = EvaluationClient(
      client: MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          jsonEncode({
            'organizationId': 7,
            'averagePercent': 50,
            'includedNorms': 2,
            'gaps': 1,
            'gapDetails': [
              {
                'partCode': '29110-3-1',
                'code': 'GP.1',
                'question': '¿Existe un plan?',
                'value': 'NC',
                'improvementAction': 'Preparar plan',
                'responsible': 'Ana',
              },
            ],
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
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(paths, ['/api/organizations/7/score']);
    expect(find.text('Equipo de prueba'), findsOneWidget);
    expect(find.text('50,0 %'), findsOneWidget);
    expect(find.text('2 partes evaluadas · 1 brecha'), findsOneWidget);
    expect(find.textContaining('ISO/IEC 29110-3-1'), findsOneWidget);
    expect(find.textContaining('ISO/IEC 29110-5-3'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Acción: Preparar plan'), 300);
    expect(find.text('¿Existe un plan?'), findsOneWidget);
    expect(find.text('Acción: Preparar plan'), findsOneWidget);
    expect(find.text('Rangos académicos de la actividad.'), findsOneWidget);
    client.close();
  });

  testWidgets('no presenta cero por ciento cuando no hay evaluaciones', (
    tester,
  ) async {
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
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados evaluados'), findsOneWidget);
    expect(find.textContaining('Todavía no hay evaluaciones'), findsOneWidget);
    expect(find.text('0,0 %'), findsNothing);
    client.close();
  });
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_checklist_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('exige seleccionar rol y registra C con evidencia', (
    tester,
  ) async {
    var saved = false;
    var finalized = false;
    String? savedEvidence;
    String? savedAction;
    final httpClient = MockClient((request) async {
      if (request.url.path == '/api/evaluations/1/answers/7/links') {
        return http.Response('{"links":[]}', 200);
      }
      if (request.url.path == '/api/evaluations/1/answers/7/attachments') {
        return http.Response(
          '{"attachments":[{"id":4,"filename":"plan.pdf","size":150}]}',
          200,
        );
      }
      if (request.url.path == '/api/evaluations/1/finalize' &&
          request.method == 'POST') {
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        finalized = true;
        return http.Response(
          '{"id":1,"partCode":"29110-5-1-2","status":"finalized","createdAt":"2026-12-06T00:00:00Z"}',
          200,
        );
      }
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
                'projectRoles': ['GP'],
                'contributorRoles': ['GP'],
                'criteria': {'C': 'El plan está aprobado y tiene fecha.'},
                'source': 'Fuente revisada de prueba',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path == '/api/evaluations/1/answers' &&
          request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'answers': [
              if (saved)
                {
                  'itemId': 7,
                  'value': 'C',
                  'responsible': 'Alexander',
                  'observation': '',
                  'observedAt': '2026-12-06T12:00:00Z',
                  'evidenceUrl': savedEvidence,
                  'naReason': null,
                  'improvementAction': savedAction,
                  'contributorRole': 'GP',
                },
            ],
          }),
          200,
        );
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
        expect(body['contributorRole'], 'GP');
        saved = true;
        savedEvidence = body['evidenceUrl'] as String?;
        savedAction = body['improvementAction'] as String?;
        return http.Response(
          jsonEncode({
            'itemId': 7,
            'value': 'C',
            'responsible': 'Alexander',
            'observation': '',
            'observedAt': '2026-12-06T12:00:00Z',
            'evidenceUrl': savedEvidence,
            'naReason': null,
            'improvementAction': savedAction,
            'contributorRole': 'GP',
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
            listVersion: 'parcial-equipo-2026-12-07',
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
    expect(find.textContaining('Autoevaluación académica'), findsOneWidget);
    expect(find.textContaining('El resultado se calcula'), findsOneWidget);
    expect(find.textContaining('Lista parcial o preliminar'), findsNothing);
    expect(find.text('0.0 % · No iniciado'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Por mejorar'), 250);
    await tester.ensureVisible(find.text('Por mejorar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Por mejorar'));
    await tester.pumpAndSettle();
    expect(
      find.text('No hay preguntas que coincidan con los filtros.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('¿Existe un plan?'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Rol responsable: Gestor de proyecto'), findsOneWidget);

    await tester.ensureVisible(find.text('Añadir detalles y evidencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir detalles y evidencia'));
    await tester.pumpAndSettle();
    expect(find.text('Selecciona un resultado'), findsOneWidget);
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selecciona un resultado antes de guardar.'),
      findsOneWidget,
    );
    expect(saved, isFalse);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cumple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cumple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    expect(find.text('Selecciona un rol antes de guardar.'), findsOneWidget);
    expect(saved, isFalse);
    Future<void> chooseRole() async {
      final select = find.byKey(const ValueKey('answer-contributor-role'));
      await tester.ensureVisible(select);
      await tester.pumpAndSettle();
      await tester.tap(select);
      await tester.pumpAndSettle();
      await tester.tap(find.text('GP · Gestor del proyecto').last);
      await tester.pumpAndSettle();
    }

    await chooseRole();
    expect(
      find.textContaining('El plan está aprobado y tiene fecha.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Alexander');
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('100.0 % · Casi conforme'), -250);
    await tester.pumpAndSettle();
    expect(find.text('100.0 % · Casi conforme'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.ensureVisible(find.text('Editar detalles y evidencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar detalles y evidencia'));
    await tester.pumpAndSettle();
    await chooseRole();
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'https://example.org/plan',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Actualizar plan');
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('100.0 % · Conforme'), -250);
    await tester.pumpAndSettle();
    expect(find.text('100.0 % · Conforme'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Respuesta: C'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Respuesta: C'), findsOneWidget);
    expect(
      find.text('Aporte registrado como Gestor del proyecto'),
      findsOneWidget,
    );
    expect(find.text('Acción de mejora: Actualizar plan'), findsOneWidget);
    await tester.ensureVisible(find.text('Archivos de evidencia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archivos de evidencia'));
    await tester.pumpAndSettle();
    expect(find.text('plan.pdf'), findsOneWidget);
    expect(find.text('Adjuntar archivo'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Cumple'))
          .style
          ?.backgroundColor
          ?.resolve({}),
      isNotNull,
    );
    await tester.scrollUntilVisible(find.text('Finalizar evaluación'), -300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finalizar evaluación'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmar finalización'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(finalized, isFalse);
    await tester.tap(find.text('Finalizar evaluación'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar finalización'));
    await tester.pumpAndSettle();
    expect(finalized, isTrue);
    expect(find.text('Evaluación finalizada'), findsOneWidget);
    expect(find.text('Editar detalles y evidencia'), findsNothing);
    client.close();
  });
}

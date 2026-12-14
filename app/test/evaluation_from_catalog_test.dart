import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/catalog/catalog_part_page.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evaluation_home_page.dart';
import 'package:iso_29110_guia/session/session_client.dart';

void main() {
  testWidgets('desde la ficha retoma el borrador y exige justificar NA', (
    tester,
  ) async {
    var saved = false;
    var starts = 0;
    final httpClient = MockClient((request) async {
      final path = request.url.path;
      if (path == '/api/organizations') {
        return http.Response(
          '{"organizations":[{"id":1,"name":"Equipo","peopleCount":4,"targetProfile":"Básico"}]}',
          200,
        );
      }
      if (path == '/api/checklists/reviewed') {
        return http.Response(
          '{"checklists":[{"id":3,"partCode":"29110-5-1-2","version":"1","itemCount":1}]}',
          200,
        );
      }
      if (path == '/api/organizations/1/evaluations' &&
          request.method == 'GET') {
        return http.Response(
          '{"evaluations":[{"id":7,"partCode":"29110-5-1-2","status":"in_progress","listVersion":"1","createdAt":"2026-12-06T12:00:00Z"}]}',
          200,
        );
      }
      if (path == '/api/organizations/1/evaluations' &&
          request.method == 'POST') {
        starts++;
      }
      if (path == '/api/evaluations/7/items') {
        return http.Response(
          '{"items":[{"id":9,"code":"GP.1","process":"GP","question":"¿Existe un plan?","expectedEvidence":"Plan","responsibleRole":"GP","projectRoles":["GP"],"contributorRoles":["GP"],"source":"Lista revisada"}]}',
          200,
        );
      }
      if (path == '/api/evaluations/7/answers' && request.method == 'GET') {
        return http.Response('{"answers":[]}', 200);
      }
      if (path == '/api/evaluations/7/score') {
        return http.Response(
          '{"score":{"percent":0,"state":"notStarted","pending":1,"gaps":0,"missingEvidence":0},"notice":""}',
          200,
        );
      }
      if (path == '/api/evaluations/7/answers/9' && request.method == 'PUT') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['value'], 'NA');
        expect(body['responsible'], 'Alexander');
        expect(
          body['naReason'],
          'La práctica no forma parte del alcance acordado.',
        );
        expect(body['contributorRole'], 'GP');
        saved = true;
        return http.Response(
          '{"itemId":9,"value":"NA","responsible":"Alexander","observation":"","observedAt":"2026-12-06T12:00:00Z","contributorRole":"GP","naReason":"La práctica no forma parte del alcance acordado."}',
          200,
        );
      }
      return http.Response('No encontrado', 404);
    });
    final client = EvaluationClient(
      client: httpClient,
      baseUri: Uri.parse('http://localhost/'),
    );
    const session = SessionData(
      displayName: 'Alexander',
      role: 'evaluator',
      csrfToken: 'csrf-de-prueba',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => CatalogPartPage(
            part: const CatalogPart(
              code: '29110-5-1-2',
              title: 'Perfil básico',
              group: 'Software',
            ),
            onEvaluatePart: (code) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EvaluationHomePage(
                  session: session,
                  client: client,
                  partCodeToEvaluate: code,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Evaluar esta norma'));
    await tester.pumpAndSettle();
    expect(find.text('¿Existe un plan?'), findsOneWidget);
    expect(find.text('Rol responsable: GP'), findsOneWidget);
    await tester.ensureVisible(find.text('No aplica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No aplica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    expect(find.text('Explica por qué la pregunta no aplica.'), findsOneWidget);
    expect(saved, isFalse);
    final role = find.byKey(const ValueKey('answer-contributor-role'));
    await tester.ensureVisible(role);
    await tester.pumpAndSettle();
    await tester.tap(role);
    await tester.pumpAndSettle();
    await tester.tap(find.text('GP · Gestor del proyecto').last);
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.first, 'Alexander');
    await tester.enterText(
      fields.last,
      'La práctica no forma parte del alcance acordado.',
    );
    await tester.tap(find.text('Guardar respuesta'));
    await tester.pumpAndSettle();
    expect(saved, isTrue);
    expect(starts, 0);
    client.close();
  });
}

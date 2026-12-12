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
  testWidgets('de la ficha a NA guardada en dos clics y sin motivo', (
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
          '{"items":[{"id":9,"code":"GP.1","process":"GP","question":"¿Existe un plan?","expectedEvidence":"Plan","responsibleRole":"Gestor","source":"Lista revisada"}]}',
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
        expect(body.containsKey('naReason'), isFalse);
        saved = true;
        return http.Response(
          '{"itemId":9,"value":"NA","responsible":"Alexander","observation":"","observedAt":"2026-12-06T12:00:00Z","evidenceUrl":null,"naReason":null}',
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
    expect(find.text('Rol responsable: Gestor'), findsOneWidget);
    await tester.ensureVisible(find.text('No aplica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No aplica'));
    await tester.pumpAndSettle();
    expect(saved, isTrue);
    expect(starts, 0);
    client.close();
  });
}

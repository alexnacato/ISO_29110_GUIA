import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evidence_links_dialog.dart';

void main() {
  testWidgets('agrega varias evidencias descritas y elimina una', (
    tester,
  ) async {
    final links = <Map<String, Object?>>[];
    var nextId = 1;
    final client = EvaluationClient(
      client: MockClient((request) async {
        expect(
          request.url.path,
          startsWith('/api/evaluations/7/answers/9/evidences'),
        );
        if (request.method == 'GET') {
          return http.Response(jsonEncode({'evidences': links}), 200);
        }
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        if (request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final row = <String, Object?>{
            'id': nextId++,
            'type': 'link',
            'url': body['url'],
            'description': body['description'],
          };
          links.add(row);
          return http.Response(jsonEncode(row), 201);
        }
        if (request.method == 'DELETE') {
          links.removeWhere(
            (row) => '${row['id']}' == request.url.pathSegments.last,
          );
          return http.Response('', 204);
        }
        return http.Response('No encontrado', 404);
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EvidenceLinksDialog(
            evaluationId: 7,
            itemId: 9,
            client: client,
            canEdit: true,
            csrfToken: 'csrf-de-prueba',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('aún no tiene enlaces'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).at(0),
      'http://example.org/plan',
    );
    await tester.enterText(find.byType(TextField).at(1), 'Plan inicial');
    await tester.tap(find.text('Agregar enlace'));
    await tester.pumpAndSettle();
    expect(find.text('Plan inicial'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).at(0),
      'https://example.org/acta',
    );
    await tester.enterText(find.byType(TextField).at(1), 'Acta firmada');
    await tester.tap(find.text('Agregar enlace'));
    await tester.pumpAndSettle();
    expect(find.text('Acta firmada'), findsOneWidget);
    expect(links, hasLength(2));

    await tester.tap(find.byTooltip('Eliminar evidencia').first);
    await tester.pumpAndSettle();
    expect(find.text('Plan inicial'), findsNothing);
    expect(find.text('Acta firmada'), findsOneWidget);
    expect(links, hasLength(1));
    client.close();
  });

  testWidgets('consultor abre enlaces pero no puede modificarlos', (
    tester,
  ) async {
    Uri? opened;
    final client = EvaluationClient(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'evidences': [
              {
                'id': 1,
                'url': 'https://example.org/plan',
                'description': 'Plan revisado',
              },
            ],
          }),
          200,
        ),
      ),
      baseUri: Uri.parse('http://localhost/'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EvidenceLinksDialog(
            evaluationId: 7,
            itemId: 9,
            client: client,
            canEdit: false,
            csrfToken: '',
            openUrl: (value) async {
              opened = value;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plan revisado'), findsOneWidget);
    expect(find.text('Agregar enlace'), findsNothing);
    expect(find.byTooltip('Eliminar evidencia'), findsNothing);
    await tester.tap(find.byTooltip('Abrir evidencia'));
    await tester.pumpAndSettle();
    expect(opened, Uri.parse('https://example.org/plan'));
    client.close();
  });
}

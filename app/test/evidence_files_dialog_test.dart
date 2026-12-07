import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/evaluation/evidence_files_dialog.dart';

void main() {
  test('el cliente envía el archivo con CSRF y codificación base64', () async {
    final client = EvaluationClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/evaluations/7/answers/9/files');
        expect(request.headers['x-csrf-token'], 'csrf-de-prueba');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['fileName'], 'acta.pdf');
        expect(body['mediaType'], 'application/pdf');
        expect(body['description'], 'Acta revisada');
        expect(base64Decode(body['contentBase64'] as String), [37, 80, 68, 70]);
        return http.Response(
          jsonEncode({
            'id': 12,
            'fileName': 'acta.pdf',
            'description': 'Acta revisada',
            'sizeBytes': 4,
            'downloadUrl': '/api/evidence-files/12/download',
          }),
          201,
        );
      }),
      baseUri: Uri.parse('http://localhost/'),
    );
    final file = await client.addEvidenceFile(
      evaluationId: 7,
      itemId: 9,
      fileName: 'acta.pdf',
      mediaType: 'application/pdf',
      bytes: [37, 80, 68, 70],
      description: ' Acta revisada ',
      csrfToken: 'csrf-de-prueba',
    );
    expect(file.id, 12);
    expect(
      client.evidenceFileDownloadUri(file).toString(),
      'http://localhost/api/evidence-files/12/download',
    );
    client.close();
  });

  testWidgets('consultor puede ver y descargar, sin controles de cambio', (
    tester,
  ) async {
    Uri? opened;
    final client = EvaluationClient(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'files': [
              {
                'id': 12,
                'fileName': 'acta.pdf',
                'description': 'Acta revisada',
                'sizeBytes': 1024,
                'downloadUrl': '/api/evidence-files/12/download',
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
          body: EvidenceFilesDialog(
            evaluationId: 7,
            itemId: 9,
            client: client,
            canEdit: false,
            csrfToken: '',
            openUrl: (uri) async {
              opened = uri;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('acta.pdf'), findsOneWidget);
    expect(find.text('Adjuntar archivo'), findsNothing);
    expect(find.byTooltip('Eliminar archivo'), findsNothing);
    await tester.tap(find.byTooltip('Descargar archivo'));
    await tester.pumpAndSettle();
    expect(
      opened.toString(),
      'http://localhost/api/evidence-files/12/download',
    );
    client.close();
  });
}

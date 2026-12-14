import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';

void main() {
  test('sube y consulta evidencias con el token de sesión', () async {
    final client = EvaluationClient(
      baseUri: Uri.parse('http://localhost/'),
      client: MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.headers['x-csrf-token'], 'token');
          final data = jsonDecode(request.body) as Map<String, dynamic>;
          expect(
            utf8.decode(base64Decode(data['contentBase64'] as String)),
            'prueba',
          );
          return http.Response('{"id":1,"filename":"prueba.txt"}', 201);
        }
        return http.Response(
          '{"attachments":[{"id":1,"filename":"prueba.txt","size":6}]}',
          200,
        );
      }),
    );
    await client.uploadAttachment(
      evaluationId: 3,
      itemId: 4,
      filename: 'prueba.txt',
      description: 'Documento de prueba',
      bytes: Uint8List.fromList(utf8.encode('prueba')),
      csrfToken: 'token',
    );
    final attachments = await client.attachments(3, 4);
    expect(attachments.single.filename, 'prueba.txt');
    client.close();
  });
}

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test(
    'publica una familia con lista versionada y exporta XLSX histórico',
    () async {
      final store = EvaluationStore.inMemory();
      addTearDown(store.close);
      const password = 'clave-de-prueba-123';
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: password,
      );
      final admin = (await store.auth.login('admin', password))!;
      final app = createServerApp(store);
      Future<Response> send(
        String method,
        String path, {
        bool auth = true,
        bool csrf = true,
        Object? body,
      }) async => await app(
        Request(
          method,
          Uri.parse('http://localhost/api/$path'),
          headers: {
            if (auth) 'cookie': 'iso29110_session=${admin.token}',
            if (auth && csrf) 'x-csrf-token': admin.csrfToken,
          },
          body: body == null ? null : jsonEncode(body),
        ),
      );
      Future<Map<String, dynamic>> json(Response response) async =>
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;

      const family = {
        'code': '25010',
        'name': 'ISO/IEC 25010',
        'archived': false,
      };
      const part = {
        'code': '25010-2023',
        'familyCode': '25010',
        'archived': false,
        'title': 'Modelo de calidad',
        'group': 'Calidad',
        'edition': '2023',
        'introduction': 'Ficha de prueba',
        'purpose': 'Describir el modelo',
        'audience': '',
        'profiles': 'Calidad de producto',
        'content': 'Resumen de prueba',
        'relationships': '',
        'citation': 'ISO/IEC 25010:2023',
        'sourceUrl': 'https://www.iso.org/',
        'consultedOn': '2026-12-14',
        'access': 'paid',
      };
      expect((await send('GET', 'admin/library', auth: false)).statusCode, 401);
      expect(
        (await send(
          'PUT',
          'admin/library/families',
          body: family,
          csrf: false,
        )).statusCode,
        403,
      );
      expect(
        (await send('PUT', 'admin/library/families', body: family)).statusCode,
        200,
      );
      expect(
        (await send('PUT', 'admin/library/parts', body: part)).statusCode,
        200,
      );
      final library = await json(await send('GET', 'library', auth: false));
      expect(library['parts'].single['familyName'], 'ISO/IEC 25010');

      Future<int> version(String suffix, String question) async {
        final response = await send(
          'POST',
          'admin/catalog',
          body: {
            'partCode': '25010-2023',
            'version': 'preliminar-admin-$suffix',
            'items': [
              {
                'code': 'A',
                'section': 'Calidad',
                'question': question,
                'expectedEvidence': 'Registro',
                'responsibleRole': 'Evaluador',
                'source': 'Prueba',
              },
            ],
          },
        );
        expect(response.statusCode, 201);
        return (await json(response))['id'] as int;
      }

      final first = await version('uno', '=Prueba & calidad');
      expect(
        (await send(
          'GET',
          'library/checklists/25010-2023',
          auth: false,
        )).statusCode,
        404,
      );
      expect(
        (await send(
          'POST',
          'admin/catalog/$first/activate',
          csrf: false,
        )).statusCode,
        403,
      );
      expect(
        (await send('POST', 'admin/catalog/$first/activate')).statusCode,
        200,
      );
      final summary = await json(
        await send('GET', 'library/checklists/25010-2023', auth: false),
      );
      expect(summary['sections'], {'Calidad': 1});
      expect(summary['reviewed'], false);

      final organization = store.createOrganization(
        name: 'Equipo',
        peopleCount: 2,
        targetProfile: 'Básico',
      );
      final route = 'organizations/${organization.id}/evaluations';
      final initial = await send(
        'POST',
        route,
        body: {'checklistVersionId': first},
      );
      expect(initial.statusCode, 201);
      final evaluation = (await json(initial))['id'];
      final second = await version('dos', 'Pregunta nueva');
      expect(
        (await send('POST', 'admin/catalog/$second/activate')).statusCode,
        200,
      );
      expect(
        (await send(
          'POST',
          route,
          body: {'checklistVersionId': first},
        )).statusCode,
        422,
      );

      final report = await send('GET', 'evaluations/$evaluation/report.xlsx');
      expect(report.statusCode, 200);
      expect(report.headers['content-type'], contains('spreadsheetml'));
      final archive = ZipDecoder().decodeBytes(
        await report.read().expand((part) => part).toList(),
      );
      final xml = utf8.decode(
        archive.findFile('xl/worksheets/sheet1.xml')!.content,
      );
      expect(xml, contains('=Prueba &amp; calidad'));
      expect(xml, isNot(contains('<f>')));
      expect(xml, isNot(contains('Pregunta nueva')));

      expect(
        (await send(
          'PUT',
          'admin/library/families',
          body: {...family, 'archived': true},
        )).statusCode,
        200,
      );
      expect(
        (await send(
          'GET',
          'library/checklists/25010-2023',
          auth: false,
        )).statusCode,
        404,
      );
      expect(
        (await send(
          'POST',
          route,
          body: {'checklistVersionId': second},
        )).statusCode,
        422,
      );
      expect(
        (await send('GET', 'evaluations/$evaluation/report.xlsx')).statusCode,
        200,
      );
    },
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/demo_scenario.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('la demostración arranca desde cero y conserva los cambios', () async {
    final root = Directory.systemTemp.createTempSync('iso-demo-test-');
    addTearDown(() => root.deleteSync(recursive: true));
    final assets = Directory.fromUri(root.uri.resolve('assets/'))..createSync();
    final destination = Directory.fromUri(root.uri.resolve('demo/'));
    final statement = File.fromUri(
      assets.uri.resolve('enunciado-mesa-ayuda-espe.pdf'),
    );
    final evidence = File.fromUri(
      assets.uri.resolve('evidencias-mesa-ayuda-espe.pdf'),
    );
    statement.writeAsStringSync('%PDF-1.4\nEnunciado de prueba\n');
    evidence.writeAsStringSync('archivo incorrecto');
    await expectLater(prepareDemo(destination, assets), throwsFormatException);
    expect(destination.existsSync(), isFalse);
    final evidenceBytes = File('../output/pdf/evidencias-mesa-ayuda-espe.pdf')
        .readAsBytesSync();
    evidence.writeAsBytesSync(evidenceBytes);
    expect(await prepareDemo(destination, assets), isTrue);

    final store = EvaluationStore.open(
      File.fromUri(destination.uri.resolve('datos.sqlite')).path,
    );
    addTearDown(store.close);
    final app = createServerApp(store);

    Future<Response> send(
      String method,
      String path, {
      ({String cookie, String csrf})? actor,
      Object? body,
    }) async => app(
      Request(
        method,
        Uri.parse('http://localhost/api$path'),
        headers: {
          if (actor != null) 'cookie': actor.cookie,
          if (actor != null) 'x-csrf-token': actor.csrf,
        },
        body: body == null ? null : jsonEncode(body),
      ),
    );
    Future<Map<String, dynamic>> object(
      Response response, [
      int status = 200,
    ]) async {
      final body = await response.readAsString();
      expect(response.statusCode, status, reason: body);
      return jsonDecode(body) as Map<String, dynamic>;
    }

    Future<({String cookie, String csrf})> login(String username) async {
      final response = await send(
        'POST',
        '/login',
        body: {'username': username, 'password': demoPassword},
      );
      final data = await object(response);
      return (
        cookie: response.headers['set-cookie']!.split(';').first,
        csrf: data['csrfToken'] as String,
      );
    }

    final admin = await login(demoAdminEmail);
    expect(
      (await object(await send('GET', '/users', actor: admin)))['users'],
      hasLength(5),
    );
    final leidy = await login('leidy.demo@ejemplo.com');
    final alexander = await login('alexander.demo@ejemplo.com');
    final jerson = await login('jerson.demo@ejemplo.com');
    final ariel = await login('ariel.demo@ejemplo.com');
    final orgs =
        (await object(
              await send('GET', '/organizations', actor: leidy),
            ))['organizations']
            as List;
    final main =
        '/organizations/${orgs.singleWhere((org) => org['name'] == demoOrganization)['id']}';
    final statementResponse = await send(
      'GET',
      '$main/work-statement/document',
      actor: jerson,
    );
    expect(statementResponse.statusCode, 200);
    expect(
      await statementResponse.readAsString(),
      statement.readAsStringSync(),
    );
    final evaluations =
        (await object(
              await send('GET', '$main/evaluations', actor: leidy),
            ))['evaluations']
            as List;
    expect(evaluations, hasLength(2));
    final published = evaluations.singleWhere(
      (cut) => cut['status'] == 'finalized',
    );
    final draft = evaluations.singleWhere(
      (cut) => cut['status'] == 'in_progress',
    );
    final closedPath = '/evaluations/${published['id']}';
    final draftPath = '/evaluations/${draft['id']}';
    final visible =
        (await object(
              await send('GET', '$main/evaluations', actor: jerson),
            ))['evaluations']
            as List;
    expect(visible.single['id'], published['id']);
    expect((await send('GET', draftPath, actor: jerson)).statusCode, 403);
    expect(
      (await send('POST', '$draftPath/finalize', actor: alexander)).statusCode,
      403,
    );

    final clientScore = await object(
      await send('GET', '$main/score', actor: jerson),
    );
    expect(clientScore['averagePercent'], closeTo(450 / 47, 0.0001));
    expect(clientScore['gaps'], 4);
    expect(clientScore['distribution'], {'C': 3, 'P': 3, 'NC': 1, 'NA': 0});
    expect(clientScore['latest'].single['score']['pending'], 40);
    expect(clientScore['latest'].single['score']['missingEvidence'], 0);
    expect(clientScore['contributions'], {
      'GP': 2,
      'AN': 1,
      'LT': 1,
      'DIS': 1,
      'PR': 1,
      'ET': 1,
    });
    final leadScore = await object(
      await send('GET', '$main/score', actor: leidy),
    );
    expect(leadScore['averagePercent'], closeTo(150 / 47, 0.0001));
    expect(leadScore['latest'].single['score']['pending'], 45);
    final items =
        (await object(
              await send('GET', '$closedPath/items', actor: jerson),
            ))['items']
            as List;
    final bas01 = items.singleWhere((item) => item['code'] == 'BAS-01')['id'];
    final attachments = '$closedPath/answers/$bas01/attachments';
    final attachment = (await object(
      await send('GET', attachments, actor: jerson),
    ))['attachments'].single;
    final downloaded = await send(
      'GET',
      '$attachments/${attachment['id']}',
      actor: jerson,
    );
    expect(downloaded.statusCode, 200);
    expect(await downloaded.readAsString(), statement.readAsStringSync());
    final links = await object(
      await send('GET', '$closedPath/answers/$bas01/links', actor: jerson),
    );
    expect(links['links'].single['url'], startsWith('https://www.iso.org/'));

    for (final (path, magic) in [
      ('$closedPath/report.pdf', '%PDF-'),
      ('$closedPath/report.xlsx', 'PK'),
      ('$main/report.pdf', '%PDF-'),
    ]) {
      final response = await send('GET', path, actor: jerson);
      expect(response.statusCode, 200);
      final bytes = await response.read().expand((chunk) => chunk).toList();
      expect(ascii.decode(bytes.take(magic.length).toList()), magic);
    }
    final csv = await send('GET', '$closedPath/report.csv', actor: jerson);
    expect(csv.statusCode, 200);
    expect(await csv.readAsString(), contains('BAS-44'));

    final draftItems =
        (await object(
              await send('GET', '$draftPath/items', actor: ariel),
            ))['items']
            as List;
    final bas21 = draftItems.singleWhere((item) => item['code'] == 'BAS-21');
    final bas22 = draftItems.singleWhere((item) => item['code'] == 'BAS-22');
    final arielAnswer = '$draftPath/answers/${bas21['id']}';
    final alexanderAnswer = '$draftPath/answers/${bas22['id']}';
    const date = '2026-12-14T12:00:00Z';
    const description = 'Página 1. Registro de revisión técnica del alcance';
    final upload = {
      'filename': 'evidencias-mesa-ayuda-espe.pdf',
      'description': description,
      'contentBase64': base64Encode(evidenceBytes),
    };
    await object(
      await send(
        'PUT',
        arielAnswer,
        actor: ariel,
        body: {
          'value': 'C',
          'responsible': 'Ariel Llumiquinga',
          'observedAt': date,
          'observation': 'El equipo técnico revisó el alcance del prototipo antes de implementar.',
          'contributorRole': 'LT',
        },
      ),
    );
    final uploaded = await object(
      await send(
        'POST',
        '$arielAnswer/attachments',
        actor: ariel,
        body: upload,
      ),
      201,
    );
    const action =
        'Escribir los pasos de instalación y probarlos en el equipo de Ariel.';
    await object(
      await send(
        'PUT',
        alexanderAnswer,
        actor: alexander,
        body: {
          'value': 'NC',
          'responsible': 'Alexander Ñacato',
          'observedAt': date,
          'observation': 'Todavía falta una guía para que otra persona pueda instalar y preparar el entorno de desarrollo.',
          'improvementAction': action,
          'contributorRole': 'PR',
        },
      ),
    );
    final demoScore = await object(
      await send('GET', '$main/score', actor: leidy),
    );
    expect(demoScore['averagePercent'], closeTo(250 / 47, 0.0001));
    expect(demoScore['distribution'], {'C': 2, 'P': 1, 'NC': 1, 'NA': 0});
    expect(demoScore['gaps'], 2);
    expect(demoScore['latest'].single['score']['pending'], 43);
    expect(demoScore['latest'].single['score']['missingEvidence'], 0);

    await object(await send('POST', '$draftPath/finalize', actor: leidy));
    final newFiles = await object(
      await send('GET', '$arielAnswer/attachments', actor: jerson),
    );
    expect(newFiles['attachments'].single['description'], description);
    final newEvidence = await send(
      'GET',
      '$arielAnswer/attachments/${uploaded['id']}',
      actor: jerson,
    );
    expect(newEvidence.statusCode, 200);
    expect(
      await newEvidence.read().expand((chunk) => chunk).toList(),
      evidenceBytes,
    );
    final newCsv = await send('GET', '$draftPath/report.csv', actor: jerson);
    expect(newCsv.statusCode, 200);
    expect(await newCsv.readAsString(), contains(action));
    expect(await prepareDemo(destination, assets), isFalse);
    final after =
        (await object(
              await send('GET', '$main/evaluations', actor: jerson),
            ))['evaluations']
            as List;
    expect(after, hasLength(2));
    expect(after.every((cut) => cut['status'] == 'finalized'), isTrue);
  }, timeout: const Timeout(Duration(minutes: 2)));
}

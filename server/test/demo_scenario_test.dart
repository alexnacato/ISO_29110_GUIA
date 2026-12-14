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
    evidence.writeAsStringSync('%PDF-1.4\nEvidencia de prueba\n');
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
    await login('ariel.demo@ejemplo.com');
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

    await object(await send('POST', '$draftPath/finalize', actor: leidy));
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

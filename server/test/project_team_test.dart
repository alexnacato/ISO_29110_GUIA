import 'dart:convert';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test(
    'equipo básico: asignación, evidencias y publicación para el cliente',
    () async {
      final store = EvaluationStore.inMemory();
      addTearDown(store.close);
      const password = 'contraseña-de-prueba';
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: password,
      );
      final admin = (await store.auth.login('admin', password))!;
      Future<LoginResult> account(String name, UserRole role) async {
        await store.auth.createUser(
          adminToken: admin.token,
          username: name,
          displayName: name,
          password: password,
          role: role,
        );
        return (await store.auth.login(name, password))!;
      }

      final analyst = await account('Ana', UserRole.evaluator);
      final lead = await account('Luis', UserRole.evaluator);
      final customer = await account('Cliente', UserRole.consultant);
      final organization = store.createOrganization(
        name: 'Equipo',
        peopleCount: 3,
        targetProfile: 'Básico',
      );
      final list = store.registerReviewedChecklist(
        partCode: '29110-5-1-2',
        version: 'para-pruebas',
        reviewedAt: DateTime.utc(2026),
        items: [
          for (final code in ['AN', 'GP'])
            ChecklistItemDraft(
              code: code,
              process: 'GP',
              question: 'Pregunta $code',
              expectedEvidence: 'Acta',
              responsibleRole: code,
              source: 'Prueba',
            ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: organization.id,
        checklistVersionId: list,
        evaluator: 'Ana',
      );
      final app = createServerApp(store);
      Future<Response> send(
        String method,
        String path,
        LoginResult actor, {
        Object? body,
        bool csrf = true,
      }) async => await app(
        Request(
          method,
          Uri.parse('http://localhost/api/$path'),
          headers: {
            'cookie': 'iso29110_session=${actor.token}',
            if (csrf) 'x-csrf-token': actor.csrfToken,
          },
          body: body == null ? null : jsonEncode(body),
        ),
      );
      final org = 'organizations/${organization.id}';
      final eval = 'evaluations/${evaluation.id}';
      final sow = '$org/work-statement';
      Future<Response> assign(
        LoginResult actor,
        LoginResult member,
        List<String> roles, {
        bool csrf = true,
      }) => send(
        'PUT',
        '$org/team/${member.user.id}',
        actor,
        body: {'roles': roles},
        csrf: csrf,
      );

      expect((await send('GET', eval, customer)).statusCode, 200);
      expect((await assign(analyst, analyst, ['GP'])).statusCode, 403);
      expect(
        (await assign(admin, analyst, ['AN'], csrf: false)).statusCode,
        403,
      );
      expect((await assign(admin, customer, ['GP'])).statusCode, 400);
      expect((await assign(admin, analyst, ['AN'])).statusCode, 200);
      expect((await send('GET', eval, lead)).statusCode, 403);
      expect((await assign(admin, lead, ['GP'])).statusCode, 200);
      expect((await assign(admin, customer, ['CL'])).statusCode, 200);
      final resumed = await send(
        'POST',
        '$org/evaluations',
        lead,
        body: {'checklistVersionId': list},
      );
      expect(resumed.statusCode, 200);
      expect(jsonDecode(await resumed.readAsString())['id'], evaluation.id);
      final analystItems = await send('GET', '$eval/items', analyst);
      expect(
        jsonDecode(await analystItems.readAsString())['items'].single['code'],
        'AN',
      );
      expect((await send('GET', '$eval/report.xlsx', analyst)).statusCode, 403);
      expect((await send('GET', eval, customer)).statusCode, 403);
      expect((await send('GET', '$eval/report.pdf', customer)).statusCode, 403);
      final draftScore = await send('GET', '$org/score', customer);
      expect(jsonDecode(await draftScore.readAsString())['latest'], isEmpty);

      final items = store.answers.itemsForVersion(list);
      final analystItem = items.singleWhere((item) => item.code == 'AN').id;
      final managerItem = items.singleWhere((item) => item.code == 'GP').id;
      const answer = {
        'value': 'NC',
        'observedAt': '2026-12-14',
        'observation': 'Pendiente',
        'responsible': 'Ana',
      };
      expect(
        (await send(
          'PUT',
          '$eval/answers/$managerItem',
          analyst,
          body: answer,
        )).statusCode,
        403,
      );
      expect(
        (await send(
          'PUT',
          '$eval/answers/$analystItem',
          analyst,
          body: answer,
        )).statusCode,
        400,
      );
      expect(
        (await send(
          'PUT',
          '$eval/answers/$analystItem',
          analyst,
          body: {...answer, 'contributorRole': 'GP'},
        )).statusCode,
        403,
      );
      final saved = await send(
        'PUT',
        '$eval/answers/$analystItem',
        analyst,
        body: {...answer, 'contributorRole': 'AN'},
      );
      expect(saved.statusCode, 200);
      expect(jsonDecode(await saved.readAsString())['contributorRole'], 'AN');
      final evidence = {
        'url': 'https://example.org/evidencia',
        'description': 'Acta',
      };
      expect(
        (await send(
          'POST',
          '$eval/answers/$analystItem/links',
          lead,
          body: evidence,
        )).statusCode,
        403,
      );
      expect(
        (await send(
          'POST',
          '$eval/answers/$analystItem/links',
          analyst,
          body: evidence,
        )).statusCode,
        201,
      );
      expect((await send('POST', '$eval/finalize', analyst)).statusCode, 403);

      final statement = {
        'title': 'Alcance inicial',
        'description': 'Entregar el sistema.',
        'document': base64Encode(ascii.encode('%PDF-1.7\n')),
      };
      expect(
        (await send('PUT', sow, analyst, body: statement)).statusCode,
        403,
      );
      expect(
        (await send(
          'PUT',
          sow,
          customer,
          body: statement,
          csrf: false,
        )).statusCode,
        403,
      );
      expect(
        (await send('PUT', sow, customer, body: statement)).statusCode,
        200,
      );
      final document = await send('GET', '$sow/document', analyst);
      expect(document.statusCode, 200);
      expect(await document.readAsString(), '%PDF-1.7\n');

      expect((await send('POST', '$eval/finalize', lead)).statusCode, 200);
      expect((await send('GET', eval, customer)).statusCode, 200);
      final dashboard = await send('GET', '$org/score', customer);
      final dashboardData = jsonDecode(await dashboard.readAsString());
      expect(dashboardData['roleScores']['AN']['NC'], 1);
      expect(dashboardData['contributions']['AN'], 1);
      expect(dashboardData['distribution']['NC'], 1);
      expect(dashboardData['history'].single['partCode'], '29110-5-1-2');
      expect(
        (await send(
          'PUT',
          '$eval/answers/$analystItem',
          analyst,
          body: {...answer, 'contributorRole': 'AN'},
        )).statusCode,
        409,
      );
      expect((await assign(admin, customer, [])).statusCode, 200);
      expect((await send('GET', eval, customer)).statusCode, 403);
    },
  );
}

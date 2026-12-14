import 'dart:convert';

import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('solo administrador crea y desactiva usuarios por HTTP', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final admin = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      final app = createServerApp(store);
      final invalidEmail = await app(
        _request(
          'POST',
          '/api/users',
          login: admin,
          csrf: true,
          body: {
            'username': 'sin-correo',
            'displayName': 'Inválido',
            'password': 'clave-de-prueba-segura',
            'role': 'evaluator',
          },
        ),
      );
      expect(invalidEmail.statusCode, 400);
      final createBody = {
        'username': 'consulta@ejemplo.org',
        'displayName': 'Consultor',
        'password': 'otra-clave-de-prueba',
        'role': 'consultant',
      };
      expect(
        (await app(
          _request('POST', '/api/users', login: admin, body: createBody),
        )).statusCode,
        403,
      );

      final created = await app(
        _request(
          'POST',
          '/api/users',
          login: admin,
          csrf: true,
          body: createBody,
        ),
      );
      expect(created.statusCode, 201);
      final data =
          jsonDecode(await created.readAsString()) as Map<String, dynamic>;
      expect(data.containsKey('password'), isFalse);
      final consultant = (await store.auth.login(
        'consulta@ejemplo.org',
        'otra-clave-de-prueba',
      ))!;
      final resetPath = '/api/users/${data['id']}/password';
      final resetBody = {'password': 'nueva-clave-segura'};
      expect(
        (await app(
          _request(
            'POST',
            resetPath,
            login: consultant,
            csrf: true,
            body: resetBody,
          ),
        )).statusCode,
        403,
      );
      expect(
        (await app(_request('POST', resetPath, login: admin, body: resetBody)))
            .statusCode,
        403,
      );
      expect(
        (await app(
          _request(
            'POST',
            resetPath,
            login: admin,
            csrf: true,
            body: {'password': 'corta'},
          ),
        )).statusCode,
        400,
      );
      expect(
        (await app(
          _request(
            'POST',
            resetPath,
            login: admin,
            csrf: true,
            body: resetBody,
          ),
        )).statusCode,
        200,
      );
      expect(store.auth.authenticate(consultant.token), isNull);
      expect(
        await store.auth.login('consulta@ejemplo.org', 'otra-clave-de-prueba'),
        isNull,
      );
      expect(
        await store.auth.login('consulta@ejemplo.org', 'nueva-clave-segura'),
        isNotNull,
      );
      expect(
        (await app(_request('GET', '/api/users', login: consultant)))
            .statusCode,
        401,
      );

      final emailChanged = await app(
        _request(
          'PATCH',
          '/api/users/${data['id']}',
          login: admin,
          csrf: true,
          body: {
            'displayName': 'Consultor',
            'role': 'consultant',
            'active': true,
            'email': 'nuevo@ejemplo.org',
          },
        ),
      );
      expect(emailChanged.statusCode, 200);
      expect(
        await store.auth.login('consulta@ejemplo.org', 'otra-clave-de-prueba'),
        isNull,
      );
      expect(
        await store.auth.login('NUEVO@EJEMPLO.ORG', 'nueva-clave-segura'),
        isNotNull,
      );

      final updated = await app(
        _request(
          'PATCH',
          '/api/users/${data['id']}',
          login: admin,
          csrf: true,
          body: {
            'displayName': 'Consultor',
            'role': 'consultant',
            'active': false,
          },
        ),
      );
      expect(updated.statusCode, 200);
      expect(store.auth.authenticate(consultant.token), isNull);

      final list = await app(_request('GET', '/api/users', login: admin));
      expect(list.statusCode, 200);
      final users =
          (jsonDecode(await list.readAsString())
                  as Map<String, dynamic>)['users']
              as List<dynamic>;
      expect(users, hasLength(2));
      expect(users.last['active'], isFalse);
    } finally {
      store.close();
    }
  });
}

Request _request(
  String method,
  String path, {
  LoginResult? login,
  bool csrf = false,
  Map<String, Object>? body,
}) => Request(
  method,
  Uri.parse('http://localhost$path'),
  headers: {
    if (login != null) 'cookie': 'iso29110_session=${login.token}',
    if (login != null && csrf) 'x-csrf-token': login.csrfToken,
  },
  body: body == null ? null : jsonEncode(body),
);

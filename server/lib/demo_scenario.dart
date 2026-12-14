import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';

import 'auth_store.dart';
import 'evaluation_store.dart';
import 'initial_checklists.dart';
import 'server_app.dart';

const demoPassword = 'EspeDemo-29110!';
const demoAdminEmail = 'admin.demo@ejemplo.com';
const demoOrganization = 'Mesa de Ayuda ESPE Demo';
const _statementFile = 'enunciado-mesa-ayuda-espe.pdf';
const _evidenceFile = 'evidencias-mesa-ayuda-espe.pdf';

/// Publishes the database only after each step has succeeded.
Future<bool> prepareDemo(Directory destination, Directory assets) async {
  final separator = Platform.pathSeparator;
  if (destination.existsSync()) {
    if (File('${destination.path}${separator}datos.sqlite').existsSync()) {
      return false;
    }
    throw StateError(
      'El directorio de demostración existe sin su base de datos.',
    );
  }
  final files = <String, String>{};
  for (final name in [_statementFile, _evidenceFile]) {
    final bytes = File('${assets.path}$separator$name').readAsBytesSync();
    if (bytes.length < 5 ||
        ascii.decode(bytes.take(5).toList(), allowInvalid: true) != '%PDF-') {
      throw FormatException('El archivo $name debe ser un PDF.');
    }
    files[name] = base64Encode(bytes);
  }
  destination.parent.createSync(recursive: true);
  final staging = destination.parent.createTempSync('.preparando-demo-');
  try {
    final store = EvaluationStore.open(
      '${staging.path}${separator}datos.sqlite',
    );
    try {
      await _seed(store, files);
    } finally {
      store.close();
    }
    staging.renameSync(destination.path);
  } finally {
    if (staging.existsSync()) staging.deleteSync(recursive: true);
  }
  return true;
}

const _members = [
  (
    email: 'leidy.demo@ejemplo.com',
    name: 'Leidy Saraguro',
    role: 'evaluator',
    roles: ['GP'],
  ),
  (
    email: 'ariel.demo@ejemplo.com',
    name: 'Ariel Llumiquinga',
    role: 'evaluator',
    roles: ['LT', 'AN'],
  ),
  (
    email: 'alexander.demo@ejemplo.com',
    name: 'Alexander Ñacato',
    role: 'evaluator',
    roles: ['DIS', 'PR', 'ET'],
  ),
  (
    email: 'jerson.demo@ejemplo.com',
    name: 'Jerson Llumiquinga',
    role: 'consultant',
    roles: ['CL'],
  ),
];

const _basicAnswers = [
  _DemoAnswer(
    'BAS-01',
    'GP',
    'C',
    'El enunciado acordado describe el prototipo, su alcance y los entregables.',
    file: _statementFile,
    description: 'Alcance y entregables del prototipo.',
  ),
  _DemoAnswer(
    'BAS-23',
    'AN',
    'P',
    'Se registraron la creación de solicitudes, la consulta de estado y la asignación. Aún falta documentar quién puede cerrar una solicitud y en qué condiciones.',
    action: 'Revisar el cierre con Jerson y añadir la regla a la lista de requisitos.',
    file: _evidenceFile,
    description: 'Página 1. Requisitos iniciales y regla de cierre pendiente.',
  ),
  _DemoAnswer(
    'BAS-21',
    'LT',
    'C',
    'El equipo técnico revisó el alcance del prototipo local antes de implementar y confirmó las funciones incluidas.',
    file: _evidenceFile,
    description: 'Página 1. Registro de revisión técnica del alcance.',
  ),
  _DemoAnswer(
    'BAS-28',
    'DIS',
    'C',
    'El diseño identifica el formulario web, el servicio de solicitudes y el almacenamiento local.',
    file: _evidenceFile,
    description: 'Página 2. Componentes de la solución.',
  ),
  _DemoAnswer(
    'BAS-22',
    'PR',
    'NC',
    'El equipo aún no tiene un entorno de desarrollo que otro integrante pueda instalar y poner en marcha siguiendo instrucciones.',
    action: 'Documentar los requisitos de instalación y preparar el entorno en el equipo de Ariel.',
  ),
  _DemoAnswer(
    'BAS-36',
    'ET',
    'P',
    'El formulario guardó una solicitud y permitió consultarla. Queda pendiente comprobar el recorrido de asignación de responsable.',
    action: 'Ejecutar la prueba de asignación y guardar el resultado.',
    file: _evidenceFile,
    description: 'Página 2. Pruebas de integración del prototipo.',
  ),
  _DemoAnswer(
    'BAS-44',
    'GP',
    'P',
    'Jerson recibió el prototipo v0.1. La aceptación formal queda pendiente hasta probar la asignación de solicitudes y verificar la instalación.',
    action: 'Completar las pruebas con Jerson y registrar su decisión en el acta de aceptación.',
    file: _evidenceFile,
    description: 'Página 3. Constancia de recepción del prototipo v0.1.',
  ),
];

class _DemoAnswer {
  const _DemoAnswer(
    this.code,
    this.role,
    this.value,
    this.observation, {
    this.action = '',
    this.file,
    this.description = '',
  });

  final String code;
  final String role;
  final String value;
  final String observation;
  final String action;
  final String? file;
  final String description;
}

Future<void> _seed(EvaluationStore store, Map<String, String> files) async {
  installInitialChecklists(store);
  await store.auth.createInitialAdmin(
    username: demoAdminEmail,
    displayName: 'Administrador de demostración',
    password: demoPassword,
  );
  final api = _SeedApi(createServerApp(store, secureCookies: false));
  final admin = await api.login(demoAdminEmail);
  final members = <String, _SeedSession>{};
  for (final member in _members) {
    await api.json(
      'POST',
      '/users',
      session: admin,
      status: 201,
      body: {
        'username': member.email,
        'displayName': member.name,
        'role': member.role,
        'password': demoPassword,
      },
    );
    members[member.email] = await api.login(member.email);
  }
  final lead = members[_members.first.email]!;
  final client = members[_members.last.email]!;
  final byRole = {
    for (final member in _members)
      for (final role in member.roles) role: members[member.email]!,
  };

  Future<String> organization(String name) async {
    final data = await api.json(
      'POST',
      '/organizations',
      session: admin,
      status: 201,
      body: {'name': name, 'peopleCount': 4, 'targetProfile': 'Básico'},
    );
    final path = '/organizations/${data['id']}';
    for (final member in _members) {
      final user = members[member.email]!;
      await api.json(
        'PUT',
        '$path/team/${user.id}',
        session: admin,
        body: {'roles': member.roles},
      );
    }
    await api.json(
      'PUT',
      '$path/work-statement',
      session: client,
      body: {
        'title': 'Prototipo de mesa de ayuda para la ESPE',
        'description': 'Crear un prototipo web para que un estudiante registre una solicitud de soporte y consulte su estado. El operador podrá asignar un responsable y actualizar el estado. La demostración se realizará en una instalación local con datos ficticios. Se entregarán el prototipo, una guía de instalación y un registro de las pruebas de uso. El despliegue remoto queda fuera del alcance.',
        'document': files[_statementFile]!,
      },
    );
    return path;
  }

  Future<void> cut(
    String org,
    int list,
    Iterable<_DemoAnswer> answers, {
    required bool finalize,
  }) async {
    final data = await api.json(
      'POST',
      '$org/evaluations',
      session: lead,
      status: 201,
      body: {'checklistVersionId': list},
    );
    final path = '/evaluations/${data['id']}';
    final itemData = await api.json('GET', '$path/items', session: lead);
    final items = {
      for (final item in itemData['items'] as List) item['code']: item['id'],
    };
    for (final answer in answers) {
      final actor = answer.role.isEmpty ? lead : byRole[answer.role]!;
      final item =
          items[answer.code] ??
          (throw StateError('Falta ${answer.code} en la lista.'));
      final answerPath = '$path/answers/$item';
      await api.json(
        'PUT',
        answerPath,
        session: actor,
        body: {
          'value': answer.value,
          'responsible': actor.name,
          'observedAt': '2026-12-14',
          'observation': answer.observation,
          'improvementAction': answer.action,
          if (answer.role.isNotEmpty) 'contributorRole': answer.role,
        },
      );
      if (answer.file case final file?) {
        await api.json(
          'POST',
          '$answerPath/attachments',
          session: actor,
          status: 201,
          body: {
            'filename': file,
            'description': answer.description,
            'contentBase64': files[file]!,
          },
        );
      }
      if (answer.code == 'BAS-01') {
        await api.json(
          'POST',
          '$answerPath/links',
          session: actor,
          status: 201,
          body: {
            'url': 'https://www.iso.org/standard/82669.html',
            'description': 'Referencia del Perfil Básico. El alcance se comprueba en el PDF adjunto.',
          },
        );
      }
    }
    if (finalize) await api.json('POST', '$path/finalize', session: lead);
  }

  final org = await organization(demoOrganization);
  final basic = store.currentChecklists().singleWhere(
    (list) => list.partCode == '29110-5-1-2',
  );
  await cut(org, basic.id, _basicAnswers, finalize: true);
  await cut(org, basic.id, _basicAnswers.take(2), finalize: false);

  for (final actor in [admin, ...members.values]) {
    await api.json('POST', '/logout', session: actor);
  }
}

typedef _SeedSession = ({int id, String name, String cookie, String csrf});

class _SeedApi {
  _SeedApi(this.handler);

  final Handler handler;

  Future<_SeedSession> login(String email) async {
    final response = await _request(
      'POST',
      '/login',
      body: {'username': email, 'password': demoPassword},
    );
    final data = await _read(response, 'POST /login', 200);
    return (
      id: data['user']['id'] as int,
      name: data['user']['displayName'] as String,
      cookie: response.headers['set-cookie']!.split(';').first,
      csrf: data['csrfToken'] as String,
    );
  }

  Future<Map<String, dynamic>> json(
    String method,
    String path, {
    required _SeedSession session,
    int status = 200,
    Object? body,
  }) async => _read(
    await _request(method, path, session: session, body: body),
    '$method $path',
    status,
  );

  Future<Response> _request(
    String method,
    String path, {
    _SeedSession? session,
    Object? body,
  }) async => handler(
    Request(
      method,
      Uri.parse('http://localhost/api$path'),
      headers: {
        if (session != null) 'cookie': session.cookie,
        if (session != null) 'x-csrf-token': session.csrf,
        if (body != null) 'content-type': 'application/json',
      },
      body: body == null ? null : jsonEncode(body),
    ),
  );

  Future<Map<String, dynamic>> _read(
    Response response,
    String route,
    int status,
  ) async {
    final body = await response.readAsString();
    if (response.statusCode != status) {
      throw StateError('$route devolvió HTTP ${response.statusCode}: $body');
    }
    return body.isEmpty ? {} : jsonDecode(body) as Map<String, dynamic>;
  }
}

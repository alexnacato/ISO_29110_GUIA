import 'dart:io';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/auth_store.dart';

Future<void> main(List<String> args) async {
  if (args.length != 3) {
    stderr.writeln(
      'Uso: dart run bin/init_admin.dart <ruta-a-datos.sqlite> '
      '<correo> <nombre-visible>',
    );
    exitCode = 64;
    return;
  }
  if (!isValidEmail(args[1])) {
    stderr.writeln('El administrador inicial requiere un correo válido.');
    exitCode = 64;
    return;
  }
  if (!stdin.hasTerminal) {
    stderr.writeln('Se requiere una terminal para introducir la contraseña.');
    exitCode = 64;
    return;
  }
  stdout.write('Contraseña inicial (mínimo 12 caracteres): ');
  final previousEchoMode = stdin.echoMode;
  String? password;
  try {
    stdin.echoMode = false;
    password = stdin.readLineSync();
  } finally {
    stdin.echoMode = previousEchoMode;
    stdout.writeln();
  }
  if (password == null) {
    stderr.writeln('No se recibió una contraseña.');
    exitCode = 64;
    return;
  }
  final store = EvaluationStore.open(args[0]);
  try {
    await store.auth.createInitialAdmin(
      username: args[1],
      displayName: args[2],
      password: password,
    );
    stdout.writeln('Administrador inicial creado.');
  } on ArgumentError catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exitCode = 65;
  } finally {
    store.close();
  }
}

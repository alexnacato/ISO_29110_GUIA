import 'dart:io';

import 'package:iso_29110_server/auth_store.dart';
import 'package:sqlite3/sqlite3.dart';

void main(List<String> args) {
  if (args.length != 3 || !File(args[0]).existsSync()) {
    stderr.writeln(
      'Uso: dart run bin/migrate_user_email.dart <base existente> '
      '<identificador anterior> <correo>',
    );
    exitCode = 64;
    return;
  }
  final oldIdentifier = args[1].trim();
  final email = args[2].trim();
  if (oldIdentifier.isEmpty ||
      isValidEmail(oldIdentifier) ||
      !isValidEmail(email)) {
    stderr.writeln('Indica el identificador anterior y un correo válido.');
    exitCode = 64;
    return;
  }

  final db = sqlite3.open(args[0], mode: OpenMode.readWrite);
  try {
    db.execute('UPDATE users SET username = ? WHERE username = ?', [
      email,
      oldIdentifier,
    ]);
    if (db.updatedRows == 0) {
      stderr.writeln('No se encontró una cuenta con ese identificador.');
      exitCode = 65;
      return;
    }
    stdout.writeln('Correo actualizado. Usa la misma contraseña para entrar.');
  } on SqliteException catch (error) {
    if (error.extendedResultCode != SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE) {
      rethrow;
    }
    stderr.writeln('El correo ya está registrado.');
    exitCode = 65;
  } finally {
    db.close();
  }
}

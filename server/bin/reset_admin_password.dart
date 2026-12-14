import 'dart:io';

import 'package:password_guard/password_guard.dart';
import 'package:sqlite3/sqlite3.dart';

Future<void> main(List<String> args) async {
  if (args.length != 2 || !stdin.hasTerminal || !File(args[0]).existsSync()) {
    stderr.writeln(
      'Uso en terminal: dart run bin/reset_admin_password.dart <base existente> <correo administrador>',
    );
    exitCode = 64;
    return;
  }
  String? readPassword(String prompt) {
    stdout.write(prompt);
    final echo = stdin.echoMode;
    try {
      stdin.echoMode = false;
      return stdin.readLineSync();
    } finally {
      stdin.echoMode = echo;
      stdout.writeln();
    }
  }

  final password = readPassword('Nueva contraseña (mínimo 12 caracteres): ');
  final confirmation = readPassword('Repite la contraseña: ');
  if (password == null || password.length < 12 || password != confirmation) {
    stderr.writeln('Las contraseñas no coinciden o son demasiado cortas.');
    exitCode = 64;
    return;
  }
  final hash = (await PasswordGuard.hash(password: password)).hash;
  final db = sqlite3.open(args[0]);
  try {
    db.execute('BEGIN IMMEDIATE');
    try {
      final rows = db.select(
        "SELECT id FROM users WHERE username = ? AND role = 'administrator' AND active = 1",
        [args[1].trim()],
      );
      if (rows.length != 1)
        throw StateError('Administrador activo no encontrado.');
      final id = rows.single['id'];
      db.execute('UPDATE users SET password_hash = ? WHERE id = ?', [hash, id]);
      db.execute('DELETE FROM auth_sessions WHERE user_id = ?', [id]);
      db.execute('COMMIT');
      stdout.writeln('Contraseña restablecida.');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exitCode = 65;
  } finally {
    db.dispose();
  }
}

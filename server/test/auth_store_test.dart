import 'dart:io';

import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  test('una cuenta antigua migra a correo sin cambiar su contraseña', () async {
    final store = EvaluationStore.inMemory();
    try {
      final user = await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: 'clave-de-prueba-segura',
      );
      final legacySession = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      store.auth.updateUser(
        adminToken: legacySession.token,
        userId: user.id,
        displayName: 'Admin',
        role: UserRole.administrator,
        active: true,
        email: 'admin@ejemplo.org',
      );
      expect(await store.auth.login('admin', 'clave-de-prueba-segura'), isNull);
      expect(
        await store.auth.login('ADMIN@EJEMPLO.ORG', 'clave-de-prueba-segura'),
        isNotNull,
      );
    } finally {
      store.close();
    }
  });
  test('crea administrador inicial y autentica con sesión revocable', () async {
    final store = EvaluationStore.inMemory();
    try {
      final admin = await store.auth.createInitialAdmin(
        username: 'alexander',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      expect(admin.role, UserRole.administrator);
      expect(await store.auth.login('alexander', 'clave-incorrecta'), isNull);
      final login = await store.auth.login(
        'ALEXANDER',
        'clave-de-prueba-segura',
      );
      expect(login, isNotNull);
      expect(store.auth.authenticate(login!.token)?.user.id, admin.id);
      expect(store.auth.authenticate('token-falso'), isNull);
      store.auth.logout(login.token);
      expect(store.auth.authenticate(login.token), isNull);
      await expectLater(
        store.auth.createInitialAdmin(
          username: 'otro',
          displayName: 'Otro',
          password: 'otra-clave-de-prueba',
        ),
        throwsStateError,
      );
    } finally {
      store.close();
    }
  });

  test('solo el administrador crea usuarios de los otros roles', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: 'clave-de-prueba-segura',
      );
      final adminSession = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      await store.auth.createUser(
        adminToken: adminSession.token,
        username: 'evaluador',
        displayName: 'Evaluador',
        password: 'otra-clave-de-prueba',
        role: UserRole.evaluator,
      );
      final evaluatorSession = (await store.auth.login(
        'evaluador',
        'otra-clave-de-prueba',
      ))!;
      expect(evaluatorSession.user.role, UserRole.evaluator);
      await expectLater(
        store.auth.createUser(
          adminToken: evaluatorSession.token,
          username: 'consultor',
          displayName: 'Consultor',
          password: 'otra-clave-de-prueba',
          role: UserRole.consultant,
        ),
        throwsStateError,
      );
    } finally {
      store.close();
    }
  });

  test('la base solo conserva el hash de la contraseña', () async {
    final directory = Directory.systemTemp.createTempSync('iso29110-auth-');
    final path = '${directory.path}${Platform.pathSeparator}data.sqlite';
    try {
      final store = EvaluationStore.open(path);
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: 'clave-de-prueba-segura',
      );
      store.close();
      final db = sqlite3.open(path);
      final hash =
          db.select('SELECT password_hash FROM users').single['password_hash']
              as String;
      expect(hash, startsWith(r'$pg$argon2id$'));
      expect(hash, isNot(contains('clave-de-prueba-segura')));
      db.close();
    } finally {
      directory.deleteSync(recursive: true);
    }
  });

  test('cambio de rol revoca sesiones y no deja al admin sin rol', () async {
    final store = EvaluationStore.inMemory();
    try {
      final administrator = await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Admin',
        password: 'clave-de-prueba-segura',
      );
      final admin = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      final user = await store.auth.createUser(
        adminToken: admin.token,
        username: 'evaluador',
        displayName: 'Evaluador',
        password: 'otra-clave-de-prueba',
        role: UserRole.evaluator,
      );
      final evaluator = (await store.auth.login(
        'evaluador',
        'otra-clave-de-prueba',
      ))!;

      store.auth.updateUser(
        adminToken: admin.token,
        userId: user.id,
        displayName: 'Consultor',
        role: UserRole.consultant,
        active: true,
      );
      expect(store.auth.authenticate(evaluator.token), isNull);
      expect(store.auth.getUser(user.id)?.role, UserRole.consultant);
      expect(store.auth.listUsers(adminToken: admin.token), hasLength(2));

      expect(
        () => store.auth.updateUser(
          adminToken: admin.token,
          userId: administrator.id,
          displayName: 'Admin',
          role: UserRole.consultant,
          active: true,
        ),
        throwsStateError,
      );
      expect(
        store.auth.getUser(administrator.id)?.role,
        UserRole.administrator,
      );

      store.auth.updateUser(
        adminToken: admin.token,
        userId: user.id,
        displayName: 'Consultor',
        role: UserRole.consultant,
        active: false,
      );
      expect(store.auth.getUser(user.id)?.active, isFalse);
      expect(
        await store.auth.login('evaluador', 'otra-clave-de-prueba'),
        isNull,
      );
    } finally {
      store.close();
    }
  });
}

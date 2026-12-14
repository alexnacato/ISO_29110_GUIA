import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:password_guard/password_guard.dart';
import 'package:sqlite3/sqlite3.dart';

enum UserRole { administrator, evaluator, consultant }

bool isValidEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim()) &&
    value.trim().length <= 254;

class AuthStore {
  AuthStore(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY,
        username TEXT NOT NULL COLLATE NOCASE UNIQUE,
        display_name TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN
          ('administrator', 'evaluator', 'consultant')),
        active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1))
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS auth_sessions (
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users(id),
        token_hash TEXT NOT NULL UNIQUE,
        csrf_token TEXT NOT NULL,
        expires_at TEXT NOT NULL
      )
    ''');
  }

  final Database _db;

  Future<UserAccount> createInitialAdmin({
    required String username,
    required String displayName,
    required String password,
  }) async {
    _validateUserInput(username, displayName, password);
    final hash = (await PasswordGuard.hash(password: password)).hash;
    _db.execute('BEGIN IMMEDIATE');
    try {
      final count =
          _db.select('SELECT COUNT(*) AS n FROM users').single['n'] as int;
      if (count != 0) {
        throw StateError('El administrador inicial ya existe.');
      }
      _insertUser(username, displayName, hash, UserRole.administrator);
      final id = _lastId;
      _db.execute('COMMIT');
      return getUser(id)!;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Future<UserAccount> createUser({
    required String adminToken,
    required String username,
    required String displayName,
    required String password,
    required UserRole role,
  }) async {
    _validateUserInput(username, displayName, password);
    final actor = authenticate(adminToken);
    if (actor == null || actor.user.role != UserRole.administrator) {
      throw StateError('Solo un administrador puede crear usuarios.');
    }
    final hash = (await PasswordGuard.hash(password: password)).hash;
    _db.execute('BEGIN IMMEDIATE');
    try {
      if (authenticate(adminToken)?.user.role != UserRole.administrator) {
        throw StateError('La sesión de administrador ya no es válida.');
      }
      _insertUser(username, displayName, hash, role);
      final id = _lastId;
      _db.execute('COMMIT');
      return getUser(id)!;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Future<LoginResult?> login(String username, String password) async {
    final rows = _db.select(
      'SELECT id, password_hash FROM users WHERE username = ? AND active = 1',
      [username.trim()],
    );
    if (rows.isEmpty ||
        !await PasswordGuard.verify(
          password: password,
          hash: rows.single['password_hash'] as String,
        )) {
      return null;
    }
    final userId = rows.single['id'] as int;
    final current = _db.select(
      'SELECT id FROM users WHERE id = ? AND active = 1 AND password_hash = ?',
      [userId, rows.single['password_hash']],
    );
    if (current.isEmpty) return null;
    final token = _randomToken();
    final csrf = _randomToken();
    final expiresAt = DateTime.now().toUtc().add(const Duration(hours: 8));
    _db.execute(
      'INSERT INTO auth_sessions (user_id, token_hash, csrf_token, expires_at) '
      'VALUES (?, ?, ?, ?)',
      [userId, _hashToken(token), csrf, expiresAt.toIso8601String()],
    );
    return LoginResult(
      token: token,
      csrfToken: csrf,
      expiresAt: expiresAt,
      user: getUser(userId)!,
    );
  }

  ActiveSession? authenticate(String token) {
    if (token.isEmpty) return null;
    final rows = _db.select(
      '''
      SELECT u.id, u.username, u.display_name, u.role, u.active,
             s.csrf_token, s.expires_at
      FROM auth_sessions s JOIN users u ON u.id = s.user_id
      WHERE s.token_hash = ? AND u.active = 1
    ''',
      [_hashToken(token)],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    final expiresAt = DateTime.parse(row['expires_at'] as String);
    if (!DateTime.now().toUtc().isBefore(expiresAt)) return null;
    return ActiveSession(
      user: UserAccount.fromRow(row),
      csrfToken: row['csrf_token'] as String,
      expiresAt: expiresAt,
    );
  }

  void logout(String token) => _db.execute(
    'DELETE FROM auth_sessions WHERE token_hash = ?',
    [_hashToken(token)],
  );

  UserAccount? getUser(int id) {
    final rows = _db.select(
      'SELECT id, username, display_name, role, active FROM users WHERE id = ?',
      [id],
    );
    return rows.isEmpty ? null : UserAccount.fromRow(rows.single);
  }

  List<UserAccount> listUsers({required String adminToken}) {
    _requireAdmin(adminToken);
    return _db
        .select(
          'SELECT id, username, display_name, role, active '
          'FROM users ORDER BY id',
        )
        .map(UserAccount.fromRow)
        .toList(growable: false);
  }

  Future<void> resetPassword({
    required String adminToken,
    required int userId,
    required String password,
  }) async {
    _requireAdmin(adminToken);
    if (password.length < 12) {
      throw ArgumentError('La contraseña requiere al menos 12 caracteres.');
    }
    final hash = (await PasswordGuard.hash(password: password)).hash;
    _db.execute('BEGIN IMMEDIATE');
    try {
      _requireAdmin(adminToken);
      if (getUser(userId) == null) throw ArgumentError.value(userId, 'userId');
      _db.execute('UPDATE users SET password_hash = ? WHERE id = ?', [
        hash,
        userId,
      ]);
      _db.execute('DELETE FROM auth_sessions WHERE user_id = ?', [userId]);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  UserAccount updateUser({
    required String adminToken,
    required int userId,
    required String displayName,
    required UserRole role,
    required bool active,
    String? email,
  }) {
    final cleanName = displayName.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }
    if (email != null && !isValidEmail(email))
      throw ArgumentError('Correo inválido.');
    _db.execute('BEGIN IMMEDIATE');
    try {
      final actor = _requireAdmin(adminToken);
      final current = getUser(userId);
      if (current == null) throw ArgumentError.value(userId, 'userId');
      if (actor.user.id == userId &&
          (!active || role != UserRole.administrator)) {
        throw StateError(
          'El administrador no puede desactivarse o quitarse su rol.',
        );
      }
      _db.execute(
        'UPDATE users SET display_name = ?, role = ?, active = ?, username = ? WHERE id = ?',
        [
          cleanName,
          role.name,
          active ? 1 : 0,
          email?.trim() ?? current.username,
          userId,
        ],
      );
      if (!active || current.role != role) {
        _db.execute('DELETE FROM auth_sessions WHERE user_id = ?', [userId]);
      }
      _db.execute('COMMIT');
      return getUser(userId)!;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  ActiveSession _requireAdmin(String token) {
    final actor = authenticate(token);
    if (actor == null || actor.user.role != UserRole.administrator) {
      throw StateError('Solo un administrador puede gestionar usuarios.');
    }
    return actor;
  }

  void _insertUser(
    String username,
    String displayName,
    String hash,
    UserRole role,
  ) => _db.execute(
    'INSERT INTO users (username, display_name, password_hash, role) '
    'VALUES (?, ?, ?, ?)',
    [username.trim(), displayName.trim(), hash, role.name],
  );

  void _validateUserInput(
    String username,
    String displayName,
    String password,
  ) {
    if (username.trim().isEmpty || displayName.trim().isEmpty) {
      throw ArgumentError('Usuario y nombre son obligatorios.');
    }
    if (password.length < 12) {
      throw ArgumentError('La contraseña requiere al menos 12 caracteres.');
    }
  }

  int get _lastId =>
      _db.select('SELECT last_insert_rowid() AS id').single['id'] as int;

  String _randomToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashToken(String token) =>
      sha256.convert(utf8.encode(token)).toString();
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
    required this.active,
  });

  final int id;
  final String username;
  final String displayName;
  final UserRole role;
  final bool active;

  factory UserAccount.fromRow(Row row) => UserAccount(
    id: row['id'] as int,
    username: row['username'] as String,
    displayName: row['display_name'] as String,
    role: UserRole.values.byName(row['role'] as String),
    active: row['active'] == 1,
  );
}

class LoginResult {
  const LoginResult({
    required this.token,
    required this.csrfToken,
    required this.expiresAt,
    required this.user,
  });

  final String token;
  final String csrfToken;
  final DateTime expiresAt;
  final UserAccount user;
}

class ActiveSession {
  const ActiveSession({
    required this.user,
    required this.csrfToken,
    required this.expiresAt,
  });

  final UserAccount user;
  final String csrfToken;
  final DateTime expiresAt;
}

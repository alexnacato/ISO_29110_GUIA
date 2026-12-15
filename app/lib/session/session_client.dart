import 'dart:convert';

import 'package:http/http.dart' as http;

bool isValidEmail(String value) {
  final email = value.trim();
  return email.length <= 254 &&
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
}

class SessionData {
  const SessionData({
    required this.displayName,
    required this.role,
    required this.csrfToken,
  });

  final String displayName;
  final String role;
  final String csrfToken;
}

class SessionException implements Exception {
  const SessionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SessionClient {
  SessionClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.base;

  final http.Client _client;
  final Uri _baseUri;

  Future<SessionData?> restore() async {
    final response = await _client.get(_baseUri.resolve('/api/session'));
    if (response.statusCode == 401) return null;
    if (response.statusCode != 200) {
      throw const SessionException('No se pudo consultar la sesión.');
    }
    return _decode(response.body);
  }

  Future<SessionData> login(String email, String password) async {
    if (!isValidEmail(email)) {
      throw const SessionException('Escribe un correo válido.');
    }
    final response = await _client.post(
      _baseUri.resolve('/api/login'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'username': email.trim(), 'password': password}),
    );
    if (response.statusCode == 401) {
      throw const SessionException('Correo o contraseña incorrectos.');
    }
    if (response.statusCode != 200) {
      throw const SessionException('No se pudo iniciar sesión.');
    }
    return _decode(response.body);
  }

  Future<void> logout(SessionData session) async {
    final response = await _client.post(
      _baseUri.resolve('/api/logout'),
      headers: {'x-csrf-token': session.csrfToken},
    );
    if (response.statusCode != 200) {
      throw const SessionException('No se pudo cerrar la sesión.');
    }
  }

  SessionData _decode(String body) {
    try {
      final value = jsonDecode(body) as Map<String, dynamic>;
      final user = value['user'] as Map<String, dynamic>;
      final displayName = user['displayName'];
      final role = user['role'];
      final csrf = value['csrfToken'];
      if (displayName is! String || role is! String || csrf is! String) {
        throw const FormatException('Respuesta incompleta.');
      }
      return SessionData(displayName: displayName, role: role, csrfToken: csrf);
    } on FormatException {
      throw const SessionException('Respuesta de sesión inválida.');
    } on TypeError {
      throw const SessionException('Respuesta de sesión inválida.');
    }
  }

  void close() => _client.close();
}

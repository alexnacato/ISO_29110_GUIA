import 'dart:convert';

import 'package:http/http.dart' as http;

class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.active,
  });

  final int id;
  final String email;
  final String displayName;
  final String role;
  final bool active;

  factory ManagedUser.fromJson(Map<String, dynamic> json) => ManagedUser(
    id: json['id'] as int,
    email: json['username'] as String,
    displayName: json['displayName'] as String,
    role: json['role'] as String,
    active: json['active'] as bool,
  );
}

class UserAdminException implements Exception {
  const UserAdminException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UserAdminClient {
  UserAdminClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.base;

  final http.Client _client;
  final Uri _baseUri;

  Future<List<ManagedUser>> users() async {
    final response = await _client.get(_baseUri.resolve('/api/users'));
    _requireStatus(response, 200);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['users'] as List<dynamic>)
        .map((row) => ManagedUser.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<ManagedUser> create({
    required String email,
    required String displayName,
    required String password,
    required String role,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('/api/users'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'username': email.trim(),
        'displayName': displayName.trim(),
        'password': password,
        'role': role,
      }),
    );
    _requireStatus(response, 201);
    return ManagedUser.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<ManagedUser> update({
    required ManagedUser user,
    required String displayName,
    required String role,
    required bool active,
    required String csrfToken,
  }) async {
    final response = await _client.patch(
      _baseUri.resolve('/api/users/${user.id}'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'displayName': displayName.trim(),
        'role': role,
        'active': active,
      }),
    );
    _requireStatus(response, 200);
    return ManagedUser.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  void _requireStatus(http.Response response, int expected) {
    if (response.statusCode == expected) return;
    final message = switch (response.statusCode) {
      401 => 'La sesión caducó. Vuelve a ingresar.',
      403 => 'Esta cuenta no tiene permiso de administrador.',
      409 =>
        'El usuario ya existe o no se puede quitar al último administrador.',
      _ => 'No se pudo guardar el usuario (${response.statusCode}).',
    };
    throw UserAdminException(message);
  }

  void close() => _client.close();
}

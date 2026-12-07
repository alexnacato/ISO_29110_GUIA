import 'dart:convert';

import 'package:http/http.dart' as http;

class ContentException implements Exception {
  const ContentException(this.message, this.status);

  final String message;
  final int status;

  @override
  String toString() => message;
}

class ContentClient {
  ContentClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.base;

  final http.Client _client;
  final Uri _baseUri;

  Future<List<Map<String, dynamic>>> families() =>
      _list('/api/content/families', 'families');
  Future<List<Map<String, dynamic>>> parts() =>
      _list('/api/content/parts', 'parts');
  Future<List<Map<String, dynamic>>> sections(int partId) =>
      _list('/api/content/parts/$partId/sections', 'sections');
  Future<List<Map<String, dynamic>>> items(int sectionId) =>
      _list('/api/content/sections/$sectionId/items', 'items');

  Future<Map<String, dynamic>> create(
    String path,
    Map<String, Object?> body,
    String csrfToken,
  ) async {
    final response = await _client.post(
      _baseUri.resolve(path),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode(body),
    );
    _require(response, 201);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> update(
    String path,
    Map<String, Object?> body,
    String csrfToken,
  ) async {
    final response = await _client.put(
      _baseUri.resolve(path),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode(body),
    );
    _require(response, 200);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> delete(String path, String csrfToken) async {
    final response = await _client.delete(
      _baseUri.resolve(path),
      headers: {'x-csrf-token': csrfToken},
    );
    _require(response, 204);
  }

  Future<int> publish(int partId, String csrfToken) async {
    final response = await _client.post(
      _baseUri.resolve('/api/content/parts/$partId/publish'),
      headers: {'x-csrf-token': csrfToken},
    );
    _require(response, 201);
    return (jsonDecode(response.body)
            as Map<String, dynamic>)['checklistVersionId']
        as int;
  }

  Future<List<Map<String, dynamic>>> _list(String path, String key) async {
    final response = await _client.get(_baseUri.resolve(path));
    _require(response, 200);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data[key] as List<dynamic>)
        .map((row) => row as Map<String, dynamic>)
        .toList(growable: false);
  }

  void _require(http.Response response, int expected) {
    if (response.statusCode == expected) return;
    String? detail;
    try {
      detail =
          (jsonDecode(response.body) as Map<String, dynamic>)['error']
              as String?;
    } on FormatException {
      // La respuesta puede no ser JSON cuando falla un proxy.
    }
    throw ContentException(
      detail ?? 'No se pudo completar la solicitud (${response.statusCode}).',
      response.statusCode,
    );
  }

  void close() => _client.close();
}

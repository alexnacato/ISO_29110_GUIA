import 'dart:convert';

import 'package:http/http.dart' as http;

class OrganizationRecord {
  const OrganizationRecord({
    required this.id,
    required this.name,
    required this.peopleCount,
    required this.targetProfile,
  });

  final int id;
  final String name;
  final int peopleCount;
  final String targetProfile;

  factory OrganizationRecord.fromJson(Map<String, dynamic> json) =>
      OrganizationRecord(
        id: json['id'] as int,
        name: json['name'] as String,
        peopleCount: json['peopleCount'] as int,
        targetProfile: json['targetProfile'] as String,
      );
}

class ReviewedChecklistRecord {
  const ReviewedChecklistRecord({
    required this.id,
    required this.partCode,
    required this.version,
    required this.itemCount,
  });

  final int id;
  final String partCode;
  final String version;
  final int itemCount;

  factory ReviewedChecklistRecord.fromJson(Map<String, dynamic> json) =>
      ReviewedChecklistRecord(
        id: json['id'] as int,
        partCode: json['partCode'] as String,
        version: json['version'] as String,
        itemCount: json['itemCount'] as int,
      );
}

class EvaluationRecord {
  const EvaluationRecord({
    required this.id,
    required this.partCode,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final String partCode;
  final String status;
  final DateTime createdAt;

  factory EvaluationRecord.fromJson(Map<String, dynamic> json) =>
      EvaluationRecord(
        id: json['id'] as int,
        partCode: json['partCode'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class EvaluationClient {
  EvaluationClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.base;

  final http.Client _client;
  final Uri _baseUri;

  Future<List<OrganizationRecord>> organizations() async {
    final body = await _get('/api/organizations');
    return (body['organizations'] as List<dynamic>)
        .map(
          (entry) => OrganizationRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Future<List<ReviewedChecklistRecord>> reviewedChecklists() async {
    final body = await _get('/api/checklists/reviewed');
    return (body['checklists'] as List<dynamic>)
        .map(
          (entry) =>
              ReviewedChecklistRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Future<List<EvaluationRecord>> evaluations(int organizationId) async {
    final body = await _get('/api/organizations/$organizationId/evaluations');
    return (body['evaluations'] as List<dynamic>)
        .map(
          (entry) => EvaluationRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Future<OrganizationRecord> createOrganization({
    required String name,
    required int peopleCount,
    required String targetProfile,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('/api/organizations'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'name': name,
        'peopleCount': peopleCount,
        'targetProfile': targetProfile,
      }),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
    return OrganizationRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await _client.get(_baseUri.resolve(path));
    if (response.statusCode != 200) throw _error(response.statusCode);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  StateError _error(int status) => StateError(
    status == 401
        ? 'La sesión caducó. Vuelve a ingresar.'
        : 'No se pudo completar la solicitud ($status).',
  );

  void close() => _client.close();
}

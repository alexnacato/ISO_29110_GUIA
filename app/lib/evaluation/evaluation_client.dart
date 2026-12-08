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

class EvaluationDetailRecord {
  const EvaluationDetailRecord({
    required this.id,
    required this.organizationId,
    required this.partCode,
    required this.evaluator,
    required this.createdAt,
    required this.status,
  });

  final int id;
  final int organizationId;
  final String partCode;
  final String evaluator;
  final DateTime createdAt;
  final String status;

  factory EvaluationDetailRecord.fromJson(Map<String, dynamic> json) =>
      EvaluationDetailRecord(
        id: json['id'] as int,
        organizationId: json['organizationId'] as int,
        partCode: json['partCode'] as String,
        evaluator: json['evaluator'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        status: json['status'] as String,
      );
}

class ChecklistItemRecord {
  const ChecklistItemRecord({
    required this.id,
    required this.code,
    required this.process,
    required this.question,
    required this.expectedEvidence,
    required this.responsibleRole,
    required this.source,
  });

  final int id;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;

  factory ChecklistItemRecord.fromJson(Map<String, dynamic> json) =>
      ChecklistItemRecord(
        id: json['id'] as int,
        code: json['code'] as String,
        process: json['process'] as String,
        question: json['question'] as String,
        expectedEvidence: json['expectedEvidence'] as String,
        responsibleRole: json['responsibleRole'] as String,
        source: json['source'] as String,
      );
}

class AnswerRecord {
  const AnswerRecord({
    required this.itemId,
    required this.value,
    required this.responsible,
    required this.observation,
    required this.observedAt,
    this.evidenceUrl,
    this.naReason,
  });

  final int itemId;
  final String value;
  final String responsible;
  final String observation;
  final DateTime observedAt;
  final String? evidenceUrl;
  final String? naReason;

  factory AnswerRecord.fromJson(Map<String, dynamic> json) => AnswerRecord(
    itemId: json['itemId'] as int,
    value: json['value'] as String,
    responsible: json['responsible'] as String,
    observation: json['observation'] as String,
    observedAt: DateTime.parse(json['observedAt'] as String),
    evidenceUrl: json['evidenceUrl'] as String?,
    naReason: json['naReason'] as String?,
  );
}

class EvidenceLinkRecord {
  const EvidenceLinkRecord({
    required this.id,
    required this.url,
    required this.description,
  });

  final int id;
  final Uri url;
  final String description;

  factory EvidenceLinkRecord.fromJson(Map<String, dynamic> json) =>
      EvidenceLinkRecord(
        id: json['id'] as int,
        url: Uri.parse(json['url'] as String),
        description: json['description'] as String,
      );
}

class EvidenceFileRecord {
  const EvidenceFileRecord({
    required this.id,
    required this.fileName,
    required this.description,
    required this.sizeBytes,
    required this.downloadUrl,
  });

  final int id;
  final String fileName;
  final String description;
  final int sizeBytes;
  final String downloadUrl;

  factory EvidenceFileRecord.fromJson(Map<String, dynamic> json) =>
      EvidenceFileRecord(
        id: json['id'] as int,
        fileName: json['fileName'] as String,
        description: json['description'] as String,
        sizeBytes: json['sizeBytes'] as int,
        downloadUrl: json['downloadUrl'] as String,
      );
}

class EvaluationScoreRecord {
  const EvaluationScoreRecord({
    required this.percent,
    required this.state,
    required this.pending,
    required this.gaps,
    required this.missingEvidence,
    required this.notice,
    required this.processes,
  });

  final double? percent;
  final String state;
  final int pending;
  final int gaps;
  final int missingEvidence;
  final String notice;
  final Map<String, ProcessScoreRecord> processes;

  factory EvaluationScoreRecord.fromJson(Map<String, dynamic> json) {
    final score = json['score'] as Map<String, dynamic>;
    final rawProcesses = json['processes'] as Map<String, dynamic>? ?? const {};
    return EvaluationScoreRecord(
      percent: (score['percent'] as num?)?.toDouble(),
      state: score['state'] as String,
      pending: score['pending'] as int,
      gaps: score['gaps'] as int,
      missingEvidence: score['missingEvidence'] as int,
      notice: json['notice'] as String,
      processes: rawProcesses.map(
        (name, value) => MapEntry(
          name,
          ProcessScoreRecord.fromJson(value as Map<String, dynamic>),
        ),
      ),
    );
  }
}

class ProcessScoreRecord {
  const ProcessScoreRecord({
    required this.percent,
    required this.state,
    required this.pending,
    required this.gaps,
  });

  final double? percent;
  final String state;
  final int pending;
  final int gaps;

  factory ProcessScoreRecord.fromJson(Map<String, dynamic> json) =>
      ProcessScoreRecord(
        percent: (json['percent'] as num?)?.toDouble(),
        state: json['state'] as String,
        pending: json['pending'] as int,
        gaps: json['gaps'] as int,
      );
}

class PartScoreRecord {
  const PartScoreRecord({
    required this.evaluationId,
    required this.partCode,
    required this.createdAt,
    required this.percent,
    required this.state,
    required this.pending,
    required this.gaps,
  });

  final int evaluationId;
  final String partCode;
  final DateTime createdAt;
  final double? percent;
  final String state;
  final int pending;
  final int gaps;

  factory PartScoreRecord.fromJson(Map<String, dynamic> json) {
    final score = json['score'] as Map<String, dynamic>;
    return PartScoreRecord(
      evaluationId: json['evaluationId'] as int,
      partCode: json['partCode'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      percent: (score['percent'] as num?)?.toDouble(),
      state: score['state'] as String,
      pending: score['pending'] as int,
      gaps: score['gaps'] as int,
    );
  }
}

class OrganizationScoreRecord {
  const OrganizationScoreRecord({
    required this.averagePercent,
    required this.includedParts,
    required this.gaps,
    required this.latest,
    required this.notice,
  });

  final double? averagePercent;
  final int includedParts;
  final int gaps;
  final List<PartScoreRecord> latest;
  final String notice;

  factory OrganizationScoreRecord.fromJson(Map<String, dynamic> json) =>
      OrganizationScoreRecord(
        averagePercent: (json['averagePercent'] as num?)?.toDouble(),
        includedParts: json['includedNorms'] as int,
        gaps: json['gaps'] as int,
        latest: (json['latest'] as List<dynamic>)
            .map(
              (entry) =>
                  PartScoreRecord.fromJson(entry as Map<String, dynamic>),
            )
            .toList(growable: false),
        notice: json['notice'] as String,
      );
}

class ImprovementActionRecord {
  const ImprovementActionRecord({
    required this.description,
    required this.owner,
    required this.dueAt,
  });

  final String description;
  final String owner;
  final String dueAt;

  factory ImprovementActionRecord.fromJson(Map<String, dynamic> json) =>
      ImprovementActionRecord(
        description: json['description'] as String,
        owner: json['owner'] as String,
        dueAt: json['dueAt'] as String,
      );
}

class ImprovementGapRecord {
  const ImprovementGapRecord({
    required this.itemId,
    required this.code,
    required this.process,
    required this.question,
    required this.expectedEvidence,
    required this.value,
    required this.observation,
    required this.responsible,
    this.action,
  });

  final int itemId;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String value;
  final String observation;
  final String responsible;
  final ImprovementActionRecord? action;

  factory ImprovementGapRecord.fromJson(Map<String, dynamic> json) =>
      ImprovementGapRecord(
        itemId: json['itemId'] as int,
        code: json['code'] as String,
        process: json['process'] as String,
        question: json['question'] as String,
        expectedEvidence: json['expectedEvidence'] as String,
        value: json['value'] as String,
        observation: json['observation'] as String,
        responsible: json['responsible'] as String,
        action: json['action'] == null
            ? null
            : ImprovementActionRecord.fromJson(
                json['action'] as Map<String, dynamic>,
              ),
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

  Future<OrganizationRecord> organization(int id) async =>
      OrganizationRecord.fromJson(await _get('/api/organizations/$id'));

  Future<EvaluationDetailRecord> evaluationDetail(int id) async =>
      EvaluationDetailRecord.fromJson(await _get('/api/evaluations/$id'));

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

  Future<EvaluationRecord> startEvaluation({
    required int organizationId,
    required int checklistVersionId,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('/api/organizations/$organizationId/evaluations'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({'checklistVersionId': checklistVersionId}),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
    return EvaluationRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<EvaluationRecord> finalizeEvaluation({
    required int evaluationId,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('/api/evaluations/$evaluationId/finalize'),
      headers: {'x-csrf-token': csrfToken},
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
    return EvaluationRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<ChecklistItemRecord>> items(int evaluationId) async {
    final body = await _get('/api/evaluations/$evaluationId/items');
    return (body['items'] as List<dynamic>)
        .map(
          (entry) =>
              ChecklistItemRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Future<List<AnswerRecord>> answers(int evaluationId) async {
    final body = await _get('/api/evaluations/$evaluationId/answers');
    return (body['answers'] as List<dynamic>)
        .map((entry) => AnswerRecord.fromJson(entry as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<EvaluationScoreRecord> score(int evaluationId) async =>
      EvaluationScoreRecord.fromJson(
        await _get('/api/evaluations/$evaluationId/score'),
      );

  Future<OrganizationScoreRecord> organizationScore(int organizationId) async =>
      OrganizationScoreRecord.fromJson(
        await _get('/api/organizations/$organizationId/score'),
      );

  Future<List<ImprovementGapRecord>> gaps(int evaluationId) async {
    final body = await _get('/api/evaluations/$evaluationId/improvements');
    return (body['gaps'] as List<dynamic>)
        .map(
          (entry) =>
              ImprovementGapRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  Future<ImprovementGapRecord> saveImprovement({
    required int evaluationId,
    required int itemId,
    required String description,
    required String owner,
    required String dueAt,
    required String csrfToken,
  }) async {
    final response = await _client.put(
      _baseUri.resolve('/api/evaluations/$evaluationId/improvements/$itemId'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'description': description,
        'owner': owner,
        'dueAt': dueAt,
      }),
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
    return ImprovementGapRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AnswerRecord> saveAnswer({
    required int evaluationId,
    required int itemId,
    required String value,
    required String responsible,
    required DateTime observedAt,
    required String observation,
    required String csrfToken,
    String? evidenceUrl,
    String? naReason,
  }) async {
    final response = await _client.put(
      _baseUri.resolve('/api/evaluations/$evaluationId/answers/$itemId'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'value': value,
        'responsible': responsible,
        'observedAt': observedAt.toUtc().toIso8601String(),
        'observation': observation,
        if (evidenceUrl != null && evidenceUrl.trim().isNotEmpty)
          'evidenceUrl': evidenceUrl.trim(),
        if (naReason != null && naReason.trim().isNotEmpty)
          'naReason': naReason.trim(),
      }),
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
    return AnswerRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<EvidenceLinkRecord>> evidenceLinks({
    required int evaluationId,
    required int itemId,
  }) async {
    final body = await _get(
      '/api/evaluations/$evaluationId/answers/$itemId/evidences',
    );
    return (body['evidences'] as List<dynamic>)
        .map((row) => EvidenceLinkRecord.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<EvidenceLinkRecord> addEvidenceLink({
    required int evaluationId,
    required int itemId,
    required String url,
    required String description,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve(
        '/api/evaluations/$evaluationId/answers/$itemId/evidences',
      ),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({'url': url.trim(), 'description': description.trim()}),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
    return EvidenceLinkRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteEvidenceLink({
    required int evaluationId,
    required int itemId,
    required int evidenceId,
    required String csrfToken,
  }) async {
    final response = await _client.delete(
      _baseUri.resolve(
        '/api/evaluations/$evaluationId/answers/$itemId/evidences/$evidenceId',
      ),
      headers: {'x-csrf-token': csrfToken},
    );
    if (response.statusCode != 204) throw _error(response.statusCode);
  }

  Future<List<EvidenceFileRecord>> evidenceFiles({
    required int evaluationId,
    required int itemId,
  }) async {
    final body = await _get(
      '/api/evaluations/$evaluationId/answers/$itemId/files',
    );
    return (body['files'] as List<dynamic>)
        .map((row) => EvidenceFileRecord.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<EvidenceFileRecord> addEvidenceFile({
    required int evaluationId,
    required int itemId,
    required String fileName,
    required String mediaType,
    required List<int> bytes,
    required String description,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('/api/evaluations/$evaluationId/answers/$itemId/files'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'fileName': fileName,
        'mediaType': mediaType,
        'description': description.trim(),
        'contentBase64': base64Encode(bytes),
      }),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
    return EvidenceFileRecord.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteEvidenceFile({
    required int evaluationId,
    required int itemId,
    required int fileId,
    required String csrfToken,
  }) async {
    final response = await _client.delete(
      _baseUri.resolve(
        '/api/evaluations/$evaluationId/answers/$itemId/files/$fileId',
      ),
      headers: {'x-csrf-token': csrfToken},
    );
    if (response.statusCode != 204) throw _error(response.statusCode);
  }

  Uri evidenceFileDownloadUri(EvidenceFileRecord file) =>
      _baseUri.resolve(file.downloadUrl);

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

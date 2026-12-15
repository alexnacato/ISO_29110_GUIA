import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class OrganizationRecord {
  const OrganizationRecord({
    required this.id,
    required this.name,
    required this.peopleCount,
    required this.targetProfile,
    this.managedTeam = false,
  });

  final int id;
  final String name;
  final int peopleCount;
  final String targetProfile;
  final bool managedTeam;

  factory OrganizationRecord.fromJson(Map<String, dynamic> json) =>
      OrganizationRecord(
        id: json['id'] as int,
        name: json['name'] as String,
        peopleCount: json['peopleCount'] as int,
        targetProfile: json['targetProfile'] as String,
        managedTeam: json['managedTeam'] == true,
      );
}

class ReviewedChecklistRecord {
  const ReviewedChecklistRecord({
    required this.id,
    required this.partCode,
    required this.version,
    required this.itemCount,
    this.preferred = true,
  });

  final int id;
  final String partCode;
  final String version;
  final int itemCount;
  final bool preferred;

  factory ReviewedChecklistRecord.fromJson(Map<String, dynamic> json) =>
      ReviewedChecklistRecord(
        id: json['id'] as int,
        partCode: json['partCode'] as String,
        version: json['version'] as String,
        itemCount: json['itemCount'] as int,
        preferred: json['preferred'] as bool? ?? true,
      );
}

class EvaluationRecord {
  const EvaluationRecord({
    required this.id,
    required this.partCode,
    required this.status,
    required this.createdAt,
    this.listVersion = '',
    this.evaluator = '',
    this.scorePercent,
    this.canFinalize = true,
    this.canExport = true,
  });

  final int id;
  final String partCode;
  final String status;
  final DateTime createdAt;
  final String listVersion;
  final String evaluator;
  final double? scorePercent;
  final bool canFinalize;
  final bool canExport;

  factory EvaluationRecord.fromJson(Map<String, dynamic> json) =>
      EvaluationRecord(
        id: json['id'] as int,
        partCode: json['partCode'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        listVersion: json['listVersion'] as String? ?? '',
        evaluator: json['evaluator'] as String? ?? '',
        scorePercent: (json['scorePercent'] as num?)?.toDouble(),
        canFinalize: json['canFinalize'] as bool? ?? true,
        canExport: json['canExport'] as bool? ?? true,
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
    this.sourceUrl,
    this.canEdit = true,
    this.projectRoles = const [],
    this.contributorRoles = const [],
    this.criteria = const {},
  });

  final int id;
  final String code;
  final String process;
  final String question;
  final String expectedEvidence;
  final String responsibleRole;
  final String source;
  final String? sourceUrl;
  final bool canEdit;
  final List<String> projectRoles;
  final List<String> contributorRoles;
  final Map<String, String> criteria;

  factory ChecklistItemRecord.fromJson(
    Map<String, dynamic> json,
  ) => ChecklistItemRecord(
    id: json['id'] as int,
    code: json['code'] as String,
    process: json['process'] as String,
    question: json['question'] as String,
    expectedEvidence: json['expectedEvidence'] as String,
    responsibleRole: json['responsibleRole'] as String,
    source: json['source'] as String,
    sourceUrl: json['sourceUrl'] as String?,
    canEdit: json['canEdit'] as bool? ?? true,
    projectRoles: (json['projectRoles'] as List?)?.cast<String>() ?? const [],
    contributorRoles:
        (json['contributorRoles'] as List?)?.cast<String>() ?? const [],
    criteria: (json['criteria'] as Map?)?.cast<String, String>() ?? const {},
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
    this.improvementAction = '',
    this.contributorRole,
  });

  final int itemId;
  final String value;
  final String responsible;
  final String observation;
  final DateTime observedAt;
  final String? evidenceUrl;
  final String? naReason;
  final String improvementAction;
  final String? contributorRole;

  factory AnswerRecord.fromJson(Map<String, dynamic> json) => AnswerRecord(
    itemId: json['itemId'] as int,
    value: json['value'] as String,
    responsible: json['responsible'] as String,
    observation: json['observation'] as String,
    observedAt: DateTime.parse(json['observedAt'] as String),
    evidenceUrl: json['evidenceUrl'] as String?,
    naReason: json['naReason'] as String?,
    improvementAction: json['improvementAction'] as String? ?? '',
    contributorRole: json['contributorRole'] as String?,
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
  });

  final double? percent;
  final String state;
  final int pending;
  final int gaps;
  final int missingEvidence;
  final String notice;

  factory EvaluationScoreRecord.fromJson(Map<String, dynamic> json) {
    final score = json['score'] as Map<String, dynamic>;
    return EvaluationScoreRecord(
      percent: (score['percent'] as num?)?.toDouble(),
      state: score['state'] as String,
      pending: score['pending'] as int,
      gaps: score['gaps'] as int,
      missingEvidence: score['missingEvidence'] as int,
      notice: json['notice'] as String,
    );
  }
}

class PartScoreRecord {
  const PartScoreRecord({
    required this.partCode,
    required this.percent,
    required this.state,
    required this.pending,
    required this.gaps,
  });

  final String partCode;
  final double? percent;
  final String state;
  final int pending;
  final int gaps;

  factory PartScoreRecord.fromJson(Map<String, dynamic> json) {
    final score = json['score'] as Map<String, dynamic>;
    return PartScoreRecord(
      partCode: json['partCode'] as String,
      percent: (score['percent'] as num?)?.toDouble(),
      state: score['state'] as String,
      pending: score['pending'] as int,
      gaps: score['gaps'] as int,
    );
  }
}

class GapRecord {
  const GapRecord({
    required this.partCode,
    required this.code,
    required this.question,
    required this.value,
    required this.improvementAction,
    required this.responsible,
    this.process,
  });
  final String partCode;
  final String code;
  final String question;
  final String value;
  final String improvementAction;
  final String responsible;
  final String? process;

  factory GapRecord.fromJson(Map<String, dynamic> json) => GapRecord(
    partCode: json['partCode'] as String,
    code: json['code'] as String,
    question: json['question'] as String,
    value: json['value'] as String,
    improvementAction: json['improvementAction'] as String,
    responsible: json['responsible'] as String,
    process: json['process'] as String?,
  );
}

class OrganizationScoreRecord {
  const OrganizationScoreRecord({
    required this.averagePercent,
    required this.includedParts,
    required this.gaps,
    required this.latest,
    required this.notice,
    this.gapDetails = const [],
    this.roleScores = const {},
    this.history = const [],
    this.contributions = const {},
    this.distribution = const {},
  });

  final double? averagePercent;
  final int includedParts;
  final int gaps;
  final List<PartScoreRecord> latest;
  final String notice;
  final List<GapRecord> gapDetails;
  final Map<String, ({double? percent, int pending, int total})> roleScores;
  final List<({String partCode, DateTime date, double? percent})> history;
  final Map<String, int> contributions;
  final Map<String, int> distribution;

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
        contributions:
            (json['contributions'] as Map?)?.cast<String, int>() ?? const {},
        distribution:
            (json['distribution'] as Map?)?.cast<String, int>() ?? const {},
        roleScores: {
          for (final entry
              in (json['roleScores'] as Map<String, dynamic>? ?? {}).entries)
            entry.key: (
              percent: (entry.value['percent'] as num?)?.toDouble(),
              pending: entry.value['pending'] as int,
              total: entry.value['total'] as int,
            ),
        },
        history: [
          for (final cut in (json['history'] as List? ?? []))
            (
              partCode: cut['partCode'] as String,
              date: DateTime.parse(cut['finalizedAt'] as String),
              percent: (cut['percent'] as num?)?.toDouble(),
            ),
        ],
        gapDetails: (json['gapDetails'] as List<dynamic>? ?? [])
            .map((entry) => GapRecord.fromJson(entry as Map<String, dynamic>))
            .toList(growable: false),
      );
}

class AttachmentRecord {
  const AttachmentRecord({
    required this.id,
    required this.filename,
    required this.size,
    this.description = '',
  });
  final int id;
  final String filename;
  final int size;
  final String description;
  factory AttachmentRecord.fromJson(Map<String, dynamic> json) =>
      AttachmentRecord(
        id: json['id'] as int,
        filename: json['filename'] as String,
        size: json['size'] as int,
        description: json['description'] as String? ?? '',
      );
}

class EvidenceLinkRecord {
  const EvidenceLinkRecord({
    required this.id,
    required this.url,
    required this.description,
  });
  final int id;
  final String url;
  final String description;
  factory EvidenceLinkRecord.fromJson(Map<String, dynamic> json) =>
      EvidenceLinkRecord(
        id: json['id'] as int,
        url: json['url'] as String,
        description: json['description'] as String,
      );
}

class EvaluationClient {
  EvaluationClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.base;

  final http.Client _client;
  final Uri _baseUri;

  String _attachmentPath(int evaluationId, int itemId) =>
      '/api/evaluations/$evaluationId/answers/$itemId/attachments';

  Uri attachmentUrl(int evaluationId, int itemId, int attachmentId) => _baseUri
      .resolve('${_attachmentPath(evaluationId, itemId)}/$attachmentId');

  Future<List<AttachmentRecord>> attachments(
    int evaluationId,
    int itemId,
  ) async {
    final body = await _get(_attachmentPath(evaluationId, itemId));
    return (body['attachments'] as List)
        .map((row) => AttachmentRecord.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<AttachmentRecord> uploadAttachment({
    required int evaluationId,
    required int itemId,
    required String filename,
    required String description,
    required Uint8List bytes,
    required String csrfToken,
  }) async {
    final response = await _client.post(
      _baseUri.resolve(_attachmentPath(evaluationId, itemId)),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'filename': filename,
        'description': description,
        'contentBase64': base64Encode(bytes),
      }),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
    final saved = jsonDecode(response.body) as Map<String, dynamic>;
    return AttachmentRecord(
      id: saved['id'] as int,
      filename: saved['filename'] as String,
      size: bytes.length,
      description: description,
    );
  }

  Future<void> deleteAttachment(
    int evaluationId,
    int itemId,
    int attachmentId,
    String csrfToken,
  ) async {
    final response = await _client.delete(
      attachmentUrl(evaluationId, itemId, attachmentId),
      headers: {'x-csrf-token': csrfToken},
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
  }

  String _linksPath(int evaluationId, int itemId) =>
      '/api/evaluations/$evaluationId/answers/$itemId/links';

  Future<List<EvidenceLinkRecord>> evidenceLinks(
    int evaluationId,
    int itemId,
  ) async {
    final body = await _get(_linksPath(evaluationId, itemId));
    return (body['links'] as List)
        .map((e) => EvidenceLinkRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addEvidenceLink(
    int evaluationId,
    int itemId,
    String url,
    String description,
    String csrf,
  ) async {
    final response = await _client.post(
      _baseUri.resolve(_linksPath(evaluationId, itemId)),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrf},
      body: jsonEncode({'url': url, 'description': description}),
    );
    if (response.statusCode != 201) throw _error(response.statusCode);
  }

  Future<void> deleteEvidenceLink(
    int evaluationId,
    int itemId,
    int linkId,
    String csrf,
  ) async {
    final response = await _client.delete(
      _baseUri.resolve('${_linksPath(evaluationId, itemId)}/$linkId'),
      headers: {'x-csrf-token': csrf},
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
  }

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
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw _error(response.statusCode);
    }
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

  Future<void> finalizeEvaluation(int evaluationId, String csrfToken) async {
    final response = await _client.post(
      _baseUri.resolve('/api/evaluations/$evaluationId/finalize'),
      headers: {'x-csrf-token': csrfToken},
    );
    if (response.statusCode != 200) throw _error(response.statusCode);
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
    String improvementAction = '',
    String? contributorRole,
  }) async {
    final response = await _client.put(
      _baseUri.resolve('/api/evaluations/$evaluationId/answers/$itemId'),
      headers: {'content-type': 'application/json', 'x-csrf-token': csrfToken},
      body: jsonEncode({
        'value': value,
        'responsible': responsible,
        'observedAt': observedAt.toUtc().toIso8601String(),
        'observation': observation,
        'improvementAction': improvementAction,
        if (contributorRole != null) 'contributorRole': contributorRole,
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

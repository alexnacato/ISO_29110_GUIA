import 'dart:convert';
import 'dart:io';

import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/file_evidence_api.dart';
import 'package:iso_29110_server/score_service.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('archivo privado: permisos, puntuación, borrado y cierre', () async {
    final directory = Directory.systemTemp.createTempSync('iso29110-files-');
    final store = EvaluationStore.inMemory(evidenceDirectory: directory.path);
    try {
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Alexander',
        password: 'clave-de-prueba-segura',
      );
      final admin = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      await store.auth.createUser(
        adminToken: admin.token,
        username: 'consulta',
        displayName: 'Consultor',
        password: 'otra-clave-de-prueba',
        role: UserRole.consultant,
      );
      final consultant = (await store.auth.login(
        'consulta',
        'otra-clave-de-prueba',
      ))!;
      final (evaluationId, itemId) = _createAnswer(store);
      final handler = FileEvidenceApi(store).handler;
      final path = '/api/evaluations/$evaluationId/answers/$itemId/files';
      final data = {
        'fileName': 'acta.pdf',
        'mediaType': 'application/pdf',
        'description': 'Acta de revisión',
        'contentBase64': base64Encode([37, 80, 68, 70]),
      };

      expect((await handler(_request('GET', path))).statusCode, 401);
      expect(
        (await handler(_request('POST', path, admin, data))).statusCode,
        403,
      );
      expect(
        (await handler(_request('POST', path, consultant, data, true)))
            .statusCode,
        403,
      );
      expect(
        (await handler(
          _request('POST', path, admin, {
            ...data,
            'fileName': '../acta.pdf',
          }, true),
        )).statusCode,
        400,
      );
      expect(
        (await handler(
          _request('POST', path, admin, {
            ...data,
            'mediaType': 'text/plain',
          }, true),
        )).statusCode,
        400,
      );
      expect(
        (await handler(
          _request('POST', path, admin, {
            ...data,
            'contentBase64': base64Encode(List.filled(10 * 1024 * 1024 + 1, 1)),
          }, true),
        )).statusCode,
        413,
      );
      final created = await handler(_request('POST', path, admin, data, true));
      expect(created.statusCode, 201);
      final metadata =
          jsonDecode(await created.readAsString()) as Map<String, dynamic>;
      final fileId = metadata['id'] as int;
      expect(metadata['fileName'], 'acta.pdf');
      expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
      expect(
        ScoreService(store).forEvaluation(evaluationId)?.summary.state.name,
        'compliant',
      );

      final download = await handler(
        _request('GET', '/api/evidence-files/$fileId/download', consultant),
      );
      expect(download.statusCode, 200);
      expect(download.headers['content-disposition'], contains('attachment;'));
      expect(await download.read().expand((part) => part).toList(), [
        37,
        80,
        68,
        70,
      ]);
      expect(
        (await handler(_request('GET', '/api/evidence-files/$fileId/download')))
            .statusCode,
        401,
      );
      expect(
        (await handler(
          _request('DELETE', '$path/$fileId', consultant, null, true),
        )).statusCode,
        403,
      );
      expect(
        (await handler(_request('DELETE', '$path/$fileId', admin, null, true)))
            .statusCode,
        204,
      );
      expect(
        store.getEvaluation(evaluationId)?.applicationState,
        'nearlyCompliant',
      );
      final second = await handler(_request('POST', path, admin, data, true));
      final secondId =
          (jsonDecode(await second.readAsString())
                  as Map<String, dynamic>)['id']
              as int;
      store.finalizeEvaluation(evaluationId);
      expect(
        (await handler(
          _request('DELETE', '$path/$secondId', admin, null, true),
        )).statusCode,
        409,
      );
      expect(
        (await handler(_request('GET', path, consultant))).statusCode,
        200,
      );
    } finally {
      store.close();
      for (final entry in directory.listSync()) {
        if (entry is File) entry.deleteSync();
      }
      directory.deleteSync();
    }
  });

  test('metadatos y archivo sobreviven a la reapertura', () async {
    final directory = Directory.systemTemp.createTempSync('iso29110-persist-');
    final path = '${directory.path}${Platform.pathSeparator}data.sqlite';
    final evidencePath = '${directory.path}${Platform.pathSeparator}private';
    try {
      var store = EvaluationStore.open(path, evidenceDirectory: evidencePath);
      final (evaluationId, itemId) = _createAnswer(store);
      await store.files.addFile(
        evaluationId: evaluationId,
        itemId: itemId,
        originalName: 'acta.pdf',
        mediaType: 'application/pdf',
        bytes: [37, 80, 68, 70],
        description: 'Acta',
        createdBy: 'Alexander',
      );
      store.close();
      store = EvaluationStore.open(path, evidenceDirectory: evidencePath);
      final answer = store.answers.getAnswer(
        evaluationId: evaluationId,
        itemId: itemId,
      )!;
      final file = store.files.filesForAnswer(answer.id).single;
      expect(store.files.fileFor(file).readAsBytesSync(), [37, 80, 68, 70]);
      expect(store.getEvaluation(evaluationId)?.applicationState, 'compliant');
      store.close();
    } finally {
      for (final entry in Directory(evidencePath).listSync()) {
        if (entry is File) entry.deleteSync();
      }
      Directory(evidencePath).deleteSync();
      File(path).deleteSync();
      directory.deleteSync();
    }
  });
}

(int, int) _createAnswer(EvaluationStore store) {
  final org = store.createOrganization(
    name: 'Equipo de prueba',
    peopleCount: 4,
    targetProfile: 'Básico',
  );
  final version = store.registerReviewedChecklist(
    partCode: '29110-5-1-2',
    version: 'prueba',
    reviewedAt: DateTime.utc(2026, 12, 6),
    items: const [
      ChecklistItemDraft(
        code: 'GP.1',
        process: 'GP',
        question: '¿Existe un plan?',
        expectedEvidence: 'Plan',
        responsibleRole: 'Gestor',
        source: 'Prueba',
      ),
    ],
  );
  final evaluation = store.createEvaluation(
    organizationId: org.id,
    checklistVersionId: version,
    evaluator: 'Alexander',
  );
  final item = store.answers.itemsForVersion(version).single;
  store.answers.saveAnswer(
    evaluationId: evaluation.id,
    itemId: item.id,
    value: AnswerValue.c,
    responsible: 'Responsable',
    observedAt: DateTime.utc(2026, 12, 6),
    observation: '',
    changedBy: 'Alexander',
  );
  return (evaluation.id, item.id);
}

Request _request(
  String method,
  String path, [
  LoginResult? login,
  Map<String, String>? body,
  bool csrf = false,
]) => Request(
  method,
  Uri.parse('http://localhost$path'),
  headers: {
    if (login != null) 'cookie': 'iso29110_session=${login.token}',
    if (login != null && csrf) 'x-csrf-token': login.csrfToken,
  },
  body: body == null ? null : jsonEncode(body),
);

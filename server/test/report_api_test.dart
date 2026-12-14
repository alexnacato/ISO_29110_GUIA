import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('exporta respuestas guardadas y exige una sesión', () async {
    final store = EvaluationStore.inMemory();
    try {
      await store.auth.createInitialAdmin(
        username: 'admin',
        displayName: 'Evaluador',
        password: 'clave-de-prueba-segura',
      );
      final login = (await store.auth.login(
        'admin',
        'clave-de-prueba-segura',
      ))!;
      final organization = store.createOrganization(
        name: 'Empresa, ejemplo',
        peopleCount: 3,
        targetProfile: 'Básico',
      );
      final checklist = store.registerReviewedChecklist(
        partCode: '29110-5-1-2',
        version: 'prueba',
        reviewedAt: DateTime.utc(2026, 12, 1),
        items: const [
          ChecklistItemDraft(
            code: 'GP.1',
            process: 'GP',
            question: '¿Existe un plan?',
            expectedEvidence: 'Plan',
            responsibleRole: 'GP',
            source: 'Fuente de prueba',
          ),
        ],
      );
      final evaluation = store.createEvaluation(
        organizationId: organization.id,
        checklistVersionId: checklist,
        evaluator: 'Evaluador',
      );
      final item = store.answers.itemsForVersion(checklist).single;
      store.answers.saveAnswer(
        evaluationId: evaluation.id,
        itemId: item.id,
        value: AnswerValue.c,
        responsible: 'Ana',
        observedAt: DateTime.utc(2026, 12, 1),
        observation: 'Revisado',
        improvementAction: 'Actualizar el plan',
        changedBy: 'Evaluador',
      );
      final app = createServerApp(store);
      final uri = Uri.parse(
        'http://localhost/api/evaluations/${evaluation.id}/report.csv',
      );
      expect((await app(Request('GET', uri))).statusCode, 401);
      final response = await app(
        Request(
          'GET',
          uri,
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      expect(response.statusCode, 200);
      expect(response.headers['content-type'], contains('text/csv'));
      final csv = await response.readAsString();
      expect(csv, contains('Empresa, ejemplo'));
      expect(csv, contains('¿Existe un plan?'));
      expect(csv, contains('Revisado'));
      expect(csv, contains('Actualizar el plan'));
      expect(csv, contains('Ana'));
      expect(csv, contains('Casi conforme'));
      expect(csv, contains('100,0'));
      expect(csv, contains('Generado por'));
      expect(csv, contains('Fecha de generación (UTC)'));
      expect(
        response.headers['content-disposition'],
        contains('empresa-ejemplo-29110-5-1-2-'),
      );
      expect(csv, contains('"Organización";"Empresa, ejemplo"'));
      final pdfUri = uri.replace(
        path: '/api/evaluations/${evaluation.id}/report.pdf',
      );
      expect((await app(Request('GET', pdfUri))).statusCode, 401);
      final pdf = await app(
        Request(
          'GET',
          pdfUri,
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      expect(pdf.statusCode, 200);
      expect(pdf.headers['content-type'], 'application/pdf');
      expect(pdf.headers['content-disposition'], contains('.pdf'));
      final bytes = await pdf.read().expand((part) => part).toList();
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
      final consolidatedUri = Uri.parse(
        'http://localhost/api/organizations/${organization.id}/report.pdf',
      );
      expect((await app(Request('GET', consolidatedUri))).statusCode, 401);
      final consolidated = await app(
        Request(
          'GET',
          consolidatedUri,
          headers: {'cookie': 'iso29110_session=${login.token}'},
        ),
      );
      expect(consolidated.statusCode, 200);
      expect(consolidated.headers['content-type'], 'application/pdf');
      expect(
        String.fromCharCodes(
          (await consolidated.read().expand((part) => part).toList()).take(5),
        ),
        '%PDF-',
      );
    } finally {
      store.close();
    }
  });
}

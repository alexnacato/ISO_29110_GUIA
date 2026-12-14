import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/auth_store.dart';
import 'package:iso_29110_server/basic_checklist_original.dart';
import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/initial_checklists.dart';
import 'package:iso_29110_server/official_sources.dart';
import 'package:iso_29110_server/project_team.dart';
import 'package:test/test.dart';

void main() {
  test('carga las listas revisadas sin duplicarlas al reiniciar', () {
    final store = EvaluationStore.inMemory();
    try {
      installInitialChecklists(store);
      installInitialChecklists(store);
      final lists = store.reviewedChecklists();
      expect(lists.map((list) => list.partCode).toSet(), {
        '29110-3-1',
        '29110-5-3',
        '29110-5-1-2',
        '29110-4-1',
        '29110-5-1-1',
        '29110-5-1-3',
        '29110-5-1-4',
        '29110-5-4',
      });
      expect(lists, hasLength(9));
      final available = store.availableChecklists();
      expect(available, hasLength(35));
      final current = store.currentChecklists();
      expect(current, hasLength(14));
      expect(
        current.map((list) => list.itemCount).reduce((a, b) => a + b),
        129,
      );
      expect(
        current.singleWhere((list) => list.partCode == '29110-3-1').version,
        'equipo-2026-12-06',
      );
      expect(
        current.singleWhere((list) => list.partCode == '29110-5-3').version,
        'equipo-2026-12-06',
      );
      expect(
        current.singleWhere((list) => list.partCode == '29110-5-1-2').version,
        currentBasicDraftVersion,
      );
      final choices = store.evaluationChoices();
      expect(choices, hasLength(14));
      expect(
        choices.where((list) => list.partCode == '29110-3-1'),
        hasLength(1),
      );
      expect(
        choices.where((list) => list.partCode == '29110-5-3'),
        hasLength(1),
      );
      expect(
        available.every(
          (list) =>
              officialSources[list.partCode]?.startsWith(
                'https://www.iso.org/standard/',
              ) ==
              true,
        ),
        isTrue,
      );
      expect(available.where((list) => list.reviewedAt == null), hasLength(26));
      expect(
        available.where(
          (list) => list.version == 'preliminar-original-2026-12-12-v3',
        ),
        hasLength(12),
      );
      for (final list in available.where(
        (list) => list.version == 'preliminar-original-2026-12-12-v3',
      )) {
        final items = store.answers.itemsForVersion(list.id);
        expect(items.length, greaterThanOrEqualTo(5));
        expect(items.map((item) => item.code).toSet(), hasLength(items.length));
        expect(items.every((item) => item.question.startsWith('¿')), isTrue);
        expect(
          items.every((item) => item.expectedEvidence.trim().isNotEmpty),
          isTrue,
        );
        expect(
          items.every(
            (item) => item.sourceUrl == officialSources[list.partCode],
          ),
          isTrue,
        );
      }
      expect(
        available
            .singleWhere(
              (list) => list.version == 'preliminar-agil-original-2026-12-12',
            )
            .itemCount,
        10,
      );
      expect(
        available
            .singleWhere((list) => list.version == legacyBasicDraftVersion)
            .itemCount,
        47,
      );
      expect(available.every((list) => list.itemCount >= 5), isTrue);
      final preliminary = available.firstWhere(
        (list) => list.reviewedAt == null,
      );
      final org = store.createOrganization(
        name: 'Prueba',
        peopleCount: 3,
        targetProfile: 'Básico',
      );
      final legacy = available.singleWhere(
        (list) => list.version == legacyBasicDraftVersion,
      );
      final historical = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: legacy.id,
        evaluator: 'Evaluador',
      );
      final historicalItem = store.answers
          .itemsForVersion(historical.checklistVersionId)
          .singleWhere((item) => item.code == 'BAS-44');
      final basic = current.singleWhere(
        (list) => list.partCode == basicProfileCode,
      );
      final acceptance = store.answers
          .itemsForVersion(basic.id)
          .singleWhere((item) => item.code == 'BAS-44');
      const manager = ProjectAccess(UserRole.evaluator, true, {ProjectRole.GP});
      const customer = ProjectAccess(UserRole.consultant, true, {
        ProjectRole.CL,
      });
      expect(historicalItem.responsibleRole, 'CL');
      expect(historicalItem.criteria, isEmpty);
      expect(basic.itemCount, 47);
      expect(
        manager.canAnswer(basicProfileCode, acceptance.responsibleRole),
        isTrue,
      );
      expect(
        customer.canAnswer(basicProfileCode, acceptance.responsibleRole),
        isFalse,
      );
      expect(
        acceptance.criteria[AnswerValue.c],
        contains('aceptó formalmente'),
      );
      final evaluation = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: preliminary.id,
        evaluator: 'Evaluador',
      );
      expect(evaluation.listVersion, startsWith('preliminar-'));
      expect(
        lists
            .firstWhere((list) => list.version == 'parcial-equipo-2026-12-07')
            .itemCount,
        16,
      );
      expect(
        lists
            .firstWhere((list) => list.version == 'parcial-equipo-2026-12-07')
            .version,
        contains('parcial'),
      );
      expect(
        store.answers
            .itemsForVersion(lists.first.id)
            .every((item) => item.source.isNotEmpty),
        isTrue,
      );
    } finally {
      store.close();
    }
  });
}

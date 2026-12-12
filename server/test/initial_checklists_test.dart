import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/initial_checklists.dart';
import 'package:iso_29110_server/official_sources.dart';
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
      });
      expect(lists, hasLength(3));
      final available = store.availableChecklists();
      expect(available, hasLength(28));
      final current = store.currentChecklists();
      expect(current, hasLength(14));
      expect(current.map((list) => list.itemCount).reduce((a, b) => a + b), 125);
      expect(current.every((list) => list.version.contains('original')), isTrue);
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
      expect(available.where((list) => list.reviewedAt == null), hasLength(25));
      expect(available.where((list) => list.version == 'preliminar-original-2026-12-12-v3'), hasLength(12));
      for (final list in available.where(
        (list) => list.version == 'preliminar-original-2026-12-12-v3',
      )) {
        final items = store.answers.itemsForVersion(list.id);
        expect(items.length, greaterThanOrEqualTo(5));
        expect(items.map((item) => item.code).toSet(), hasLength(items.length));
        expect(items.every((item) => item.question.startsWith('¿')), isTrue);
        expect(items.every((item) => item.expectedEvidence.trim().isNotEmpty), isTrue);
        expect(items.every((item) => item.sourceUrl == officialSources[list.partCode]), isTrue);
      }
      expect(available.singleWhere((list) => list.version == 'preliminar-agil-original-2026-12-12').itemCount, 10);
      expect(
        available.singleWhere((list) => list.version == 'preliminar-original-2026-12-12-v2').itemCount,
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
      final evaluation = store.createEvaluation(
        organizationId: org.id,
        checklistVersionId: preliminary.id,
        evaluator: 'Evaluador',
      );
      expect(evaluation.listVersion, startsWith('preliminar-'));
      expect(
        lists.singleWhere((list) => list.partCode == '29110-5-1-2').itemCount,
        16,
      );
      expect(
        lists.singleWhere((list) => list.partCode == '29110-5-1-2').version,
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

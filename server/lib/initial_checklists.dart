import 'dart:convert';

import 'answer_store.dart';
import 'agile_checklist_original.dart';
import 'basic_checklist_original.dart';
import 'evaluation_store.dart';
import 'initial_checklists_data.dart';
import 'other_checklists_original.dart';

/// Listas aprobadas por el equipo, conservando su fecha real de revisión.
void installInitialChecklists(EvaluationStore store) {
  final records = (jsonDecode(initialChecklistsJson) as List)
      .cast<Map<String, dynamic>>();
  final parts = records.map((record) => record['partCode'] as String).toSet();
  for (final part in parts) {
    final approved = part == '29110-3-1' || part == '29110-5-3';
    final basic = part == '29110-5-1-2';
    final version = basic
        ? 'parcial-equipo-2026-12-07'
        : approved
        ? 'equipo-2026-12-06'
        : 'preliminar-2026-12-10';
    if (store.availableChecklists().any(
      (list) => list.partCode == part && list.version == version,
    )) {
      continue;
    }
    final items = records
        .where((record) => record['partCode'] == part)
        .map(
          (record) => ChecklistItemDraft(
            code: record['code'] as String,
            process: record['process'] as String,
            question: record['question'] as String,
            expectedEvidence: record['expectedEvidence'] as String,
            responsibleRole: record['responsibleRole'] as String,
            source: record['source'] as String,
          ),
        )
        .toList();
    store.registerReviewedChecklist(
      partCode: part,
      version: version,
      reviewedAt: basic
          ? DateTime.utc(2026, 12, 7)
          : approved
          ? DateTime.utc(2026, 12, 6)
          : null,
      items: items,
    );
  }
  // PR #33 registra revisión interna de las listas de estas fichas. Dicha
  // revisión deja expresamente pendiente la validación completa de contenido.
  const reviewedByTeam = {
    '29110-4-1',
    '29110-5-1-1',
    '29110-5-1-2',
    '29110-5-1-3',
    '29110-5-1-4',
    '29110-5-4',
  };
  for (final part in reviewedByTeam) {
    final version = part == '29110-5-1-2'
        ? 'equipo-pr33-parcial-2026-12-07'
        : 'equipo-pr33-2026-12-07';
    if (store.availableChecklists().any(
      (list) => list.partCode == part && list.version == version,
    ))
      continue;
    final items = records
        .where((record) => record['partCode'] == part)
        .map(
          (record) => ChecklistItemDraft(
            code: record['code'] as String,
            process: record['process'] as String,
            question: record['question'] as String,
            expectedEvidence: record['expectedEvidence'] as String,
            responsibleRole: record['responsibleRole'] as String,
            source: record['source'] as String,
          ),
        )
        .toList();
    store.registerReviewedChecklist(
      partCode: part,
      version: version,
      reviewedAt: DateTime.utc(2026, 12, 7),
      items: items,
    );
  }
  for (final version in [legacyBasicDraftVersion, currentBasicDraftVersion]) {
    if (store.availableChecklists().any(
      (list) => list.partCode == '29110-5-1-2' && list.version == version,
    ))
      continue;
    store.registerReviewedChecklist(
      partCode: '29110-5-1-2',
      version: version,
      reviewedAt: null,
      items: basicChecklistOriginal(legacy: version == legacyBasicDraftVersion),
    );
  }
  const agileVersion = 'preliminar-agil-original-2026-12-12';
  if (!store.availableChecklists().any(
    (list) => list.partCode == '29110-5-4' && list.version == agileVersion,
  )) {
    store.registerReviewedChecklist(
      partCode: '29110-5-4',
      version: agileVersion,
      reviewedAt: null,
      items: agileChecklistOriginal(),
    );
  }
  const otherVersion = 'preliminar-original-2026-12-12-v3';
  for (final entry in otherChecklistsOriginal().entries) {
    if (store.availableChecklists().any(
      (list) => list.partCode == entry.key && list.version == otherVersion,
    ))
      continue;
    store.registerReviewedChecklist(
      partCode: entry.key,
      version: otherVersion,
      reviewedAt: null,
      items: entry.value,
    );
  }
}

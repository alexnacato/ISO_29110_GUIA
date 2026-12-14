import 'answer_store.dart';
import 'evaluation_store.dart';
import 'score.dart';
import 'process_classification.dart';
import 'project_team.dart';

class EvaluationScore {
  const EvaluationScore({
    required this.evaluation,
    required this.summary,
    required this.processes,
    required this.roles,
    required this.contributions,
  });

  final Evaluation evaluation;
  final ScoreSummary summary;
  final Map<String, ScoreSummary> processes;
  final Map<String, ScoreSummary> roles;
  final Map<String, int> contributions;
}

class OrganizationScore {
  const OrganizationScore({
    required this.organization,
    required this.latest,
    required this.averagePercent,
    required this.includedNorms,
    required this.gaps,
    required this.states,
  });

  final Organization organization;
  final List<EvaluationScore> latest;
  final double? averagePercent;
  final int includedNorms;
  final int gaps;
  final Map<ApplicationState, int> states;
}

/// Calcula siempre desde las respuestas guardadas para evitar cifras obsoletas.
class ScoreService {
  ScoreService(this.store);

  final EvaluationStore store;
  final ScoreCalculator calculator = const ScoreCalculator();

  EvaluationScore? forEvaluation(int id, {ProjectAccess? access}) {
    final evaluation = store.getEvaluation(id);
    if (evaluation == null) return null;
    final items = store.answers.itemsForVersion(evaluation.checklistVersionId);
    final scoreItems = <ScoreItem>[];
    final byRole = <String, List<ScoreItem>>{};
    final contributions = <String, int>{};
    final scoped =
        access?.scopesDraft(evaluation.partCode, evaluation.status) ?? false;
    final answers = {
      for (final answer in store.answers.answersForEvaluation(id))
        answer.itemId: answer,
    };
    for (final item in items) {
      if (scoped &&
          !access!.canAnswer(evaluation.partCode, item.responsibleRole))
        continue;
      final score = _scoreItem(item, answers[item.id], evaluation.partCode);
      scoreItems.add(score);
      if (evaluation.partCode == basicProfileCode) {
        for (final role in ProjectRole.parseResponsibility(
          item.responsibleRole,
        )) {
          (byRole[role.name] ??= []).add(score);
        }
      }
      if (answers[item.id]?.contributorRole case final role?) {
        contributions.update(role, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return EvaluationScore(
      evaluation: evaluation,
      summary: calculator.calculate(scoreItems),
      processes: calculator.byProcess(scoreItems),
      roles: byRole.map(
        (role, items) => MapEntry(role, calculator.calculate(items)),
      ),
      contributions: contributions,
    );
  }

  OrganizationScore? forOrganization(
    int id, {
    bool publishedOnly = false,
    ProjectAccess? access,
  }) {
    final organization = store.getOrganization(id);
    if (organization == null) return null;
    final latest = <EvaluationScore>[];
    final seenParts = <String>{};
    for (final evaluation in store.evaluationsForOrganization(id)) {
      if (publishedOnly && evaluation.status != 'finalized') continue;
      if (access?.scopesDraft(evaluation.partCode, evaluation.status) ?? false)
        continue;
      if (!seenParts.add(evaluation.partCode)) continue;
      latest.add(forEvaluation(evaluation.id)!);
    }
    final included = latest.where(
      (result) =>
          result.summary.evaluated > 0 && result.summary.percent != null,
    );
    final scores = included.toList(growable: false);
    final average = scores.isEmpty
        ? null
        : scores
                  .map((result) => result.summary.percent!)
                  .reduce((a, b) => a + b) /
              scores.length;
    final states = <ApplicationState, int>{};
    for (final result in latest) {
      final state = result.summary.state;
      states[state] = (states[state] ?? 0) + 1;
    }
    return OrganizationScore(
      organization: organization,
      latest: List.unmodifiable(latest),
      averagePercent: average,
      includedNorms: scores.length,
      gaps: latest.fold(0, (sum, result) => sum + result.summary.gaps),
      states: Map.unmodifiable(states),
    );
  }

  ScoreItem _scoreItem(ChecklistItem item, Answer? answer, String partCode) =>
      ScoreItem(
        process: processForItem(partCode, item.code, item.process) ?? '',
        value: answer?.value,
        hasEvidence:
            answer != null &&
            ((answer.evidenceUrl?.isNotEmpty ?? false) ||
                store.answers.hasAttachments(answer.id) ||
                store.answers.hasEvidenceLinks(answer.id)),
      );
}

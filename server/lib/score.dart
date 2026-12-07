import 'answer_store.dart';

enum ApplicationState {
  notStarted,
  starting,
  progressing,
  nearlyCompliant,
  compliant,
  notApplicable,
}

class ScoreItem {
  const ScoreItem({
    required this.process,
    this.value,
    this.hasEvidence = false,
  });

  final String process;
  final AnswerValue? value;
  final bool hasEvidence;
}

class ScoreSummary {
  const ScoreSummary({
    required this.total,
    required this.c,
    required this.p,
    required this.nc,
    required this.na,
    required this.pending,
    required this.missingEvidence,
    required this.percent,
    required this.state,
  });

  final int total;
  final int c;
  final int p;
  final int nc;
  final int na;
  final int pending;
  final int missingEvidence;
  final double? percent;
  final ApplicationState state;

  int get evaluated => c + p + nc;
  int get gaps => p + nc;
}

/// La clasificación usa fracciones enteras, sin redondear el porcentaje.
class ScoreCalculator {
  const ScoreCalculator();

  ScoreSummary calculate(Iterable<ScoreItem> items) {
    var total = 0;
    var c = 0;
    var p = 0;
    var nc = 0;
    var na = 0;
    var pending = 0;
    var missingEvidence = 0;
    for (final item in items) {
      total++;
      switch (item.value) {
        case AnswerValue.c:
          c++;
          if (!item.hasEvidence) missingEvidence++;
        case AnswerValue.p:
          p++;
        case AnswerValue.nc:
          nc++;
        case AnswerValue.na:
          na++;
        case null:
          pending++;
      }
    }
    final applicable = total - na;
    final weightedTwice = 2 * c + p;
    final double? percent = applicable == 0
        ? null
        : weightedTwice * 50 / applicable;
    final ApplicationState state;
    if (applicable == 0) {
      state = ApplicationState.notApplicable;
    } else if (c + p + nc == 0) {
      state = ApplicationState.notStarted;
    } else if (weightedTwice * 100 < 2 * applicable * 40) {
      state = ApplicationState.starting;
    } else if (weightedTwice * 100 < 2 * applicable * 80) {
      state = ApplicationState.progressing;
    } else if (weightedTwice < 2 * applicable || missingEvidence > 0) {
      state = ApplicationState.nearlyCompliant;
    } else {
      state = ApplicationState.compliant;
    }
    return ScoreSummary(
      total: total,
      c: c,
      p: p,
      nc: nc,
      na: na,
      pending: pending,
      missingEvidence: missingEvidence,
      percent: percent,
      state: state,
    );
  }

  Map<String, ScoreSummary> byProcess(Iterable<ScoreItem> items) {
    final groups = <String, List<ScoreItem>>{};
    for (final item in items) {
      final process = item.process.trim();
      if (process.isNotEmpty) {
        groups.putIfAbsent(process, () => []).add(item);
      }
    }
    return groups.map(
      (process, members) => MapEntry(process, calculate(members)),
    );
  }
}

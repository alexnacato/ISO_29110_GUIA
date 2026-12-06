import 'package:iso_29110_server/answer_store.dart';
import 'package:iso_29110_server/score.dart';
import 'package:test/test.dart';

void main() {
  const calculator = ScoreCalculator();

  test('aplica la fórmula y mantiene pendientes en el denominador', () {
    final result = calculator.calculate(_items(c: 4, p: 2, nc: 2, na: 2));
    expect(result.total, 10);
    expect(result.percent, 62.5);
    expect(result.state, ApplicationState.progressing);
    expect(result.gaps, 4);

    final partial = calculator.calculate(_items(c: 5, pending: 5));
    expect(partial.percent, 50);
    expect(partial.pending, 5);
  });

  test('maneja sin respuestas, todos NA y cero por NC', () {
    final empty = calculator.calculate(_items(pending: 4));
    expect(empty.percent, 0);
    expect(empty.state, ApplicationState.notStarted);
    expect(calculator.calculate(_items(na: 3)).percent, isNull);
    expect(
      calculator.calculate(_items(na: 3)).state,
      ApplicationState.notApplicable,
    );
    final zero = calculator.calculate(_items(nc: 4));
    expect(zero.percent, 0);
    expect(zero.state, ApplicationState.starting);
  });

  test('clasifica con valor exacto y exige evidencia para Conforme', () {
    expect(
      calculator.calculate(_items(c: 79, pending: 121)).state,
      ApplicationState.starting,
    ); // 39,5 %
    expect(
      calculator.calculate(_items(c: 2, nc: 3)).state,
      ApplicationState.progressing,
    ); // 40 %
    expect(
      calculator.calculate(_items(c: 159, nc: 41)).state,
      ApplicationState.progressing,
    ); // 79,5 %
    expect(
      calculator.calculate(_items(c: 4, nc: 1)).state,
      ApplicationState.nearlyCompliant,
    ); // 80 %
    expect(
      calculator.calculate(_items(c: 249, nc: 1)).state,
      ApplicationState.nearlyCompliant,
    ); // 99,6 %
    final noEvidence = calculator.calculate(_items(c: 2, missingEvidence: 1));
    expect(noEvidence.percent, 100);
    expect(noEvidence.missingEvidence, 1);
    expect(noEvidence.state, ApplicationState.nearlyCompliant);
    expect(
      calculator.calculate(_items(c: 2)).state,
      ApplicationState.compliant,
    );
  });

  test('calcula procesos sobre sus propios ítems y norma sobre todos', () {
    final items = [
      ..._items(c: 3, p: 2, nc: 1, process: 'GP'),
      ..._items(c: 4, process: 'IS'),
    ];
    final byProcess = calculator.byProcess(items);
    expect(byProcess['GP']!.percent, closeTo(66.6667, 0.001));
    expect(byProcess['IS']!.percent, 100);
    expect(calculator.calculate(items).percent, 80);
  });
}

List<ScoreItem> _items({
  int c = 0,
  int p = 0,
  int nc = 0,
  int na = 0,
  int pending = 0,
  int missingEvidence = 0,
  String process = '',
}) => [
  for (var i = 0; i < c; i++)
    ScoreItem(
      process: process,
      value: AnswerValue.c,
      hasEvidence: i >= missingEvidence,
    ),
  for (var i = 0; i < p; i++) ScoreItem(process: process, value: AnswerValue.p),
  for (var i = 0; i < nc; i++)
    ScoreItem(process: process, value: AnswerValue.nc),
  for (var i = 0; i < na; i++)
    ScoreItem(process: process, value: AnswerValue.na),
  for (var i = 0; i < pending; i++) ScoreItem(process: process),
];

import 'package:flutter/material.dart';

import '../session/session_client.dart';
import 'evaluation_checklist_page.dart';
import 'evaluation_client.dart';

class EvaluationHistoryPage extends StatefulWidget {
  const EvaluationHistoryPage({
    required this.partCode,
    required this.partLabel,
    required this.evaluations,
    required this.session,
    required this.client,
    super.key,
  });

  final String partCode;
  final String partLabel;
  final List<EvaluationRecord> evaluations;
  final SessionData session;
  final EvaluationClient client;

  @override
  State<EvaluationHistoryPage> createState() => _EvaluationHistoryPageState();
}

class _HistoryEntry {
  const _HistoryEntry(this.evaluation, this.detail, this.score, this.counts);

  final EvaluationRecord evaluation;
  final EvaluationDetailRecord detail;
  final EvaluationScoreRecord score;
  final Map<String, int> counts;

  int count(String value) => counts[value] ?? 0;
}

class _EvaluationHistoryPageState extends State<EvaluationHistoryPage> {
  List<_HistoryEntry> entries = const [];
  bool loading = true;
  String? error;
  int? recentId;
  int? previousId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    final records =
        widget.evaluations
            .where((evaluation) => evaluation.partCode == widget.partCode)
            .toList()
          ..sort((a, b) {
            final byDate = b.createdAt.compareTo(a.createdAt);
            return byDate != 0 ? byDate : b.id.compareTo(a.id);
          });
    try {
      final loaded = await Future.wait(
        records.map((record) async {
          final values = await Future.wait<Object>([
            widget.client.evaluationDetail(record.id),
            widget.client.score(record.id),
            widget.client.answers(record.id),
          ]);
          final counts = <String, int>{};
          for (final answer in values[2] as List<AnswerRecord>) {
            counts[answer.value] = (counts[answer.value] ?? 0) + 1;
          }
          final detail = values[0] as EvaluationDetailRecord;
          return _HistoryEntry(
            EvaluationRecord(
              id: detail.id,
              partCode: detail.partCode,
              status: detail.status,
              createdAt: detail.createdAt,
            ),
            detail,
            values[1] as EvaluationScoreRecord,
            counts,
          );
        }),
      );
      if (!mounted) return;
      setState(() {
        entries = loaded;
        recentId = loaded.any((entry) => entry.evaluation.id == recentId)
            ? recentId
            : loaded.firstOrNull?.evaluation.id;
        previousId = loaded.any((entry) => entry.evaluation.id == previousId)
            ? previousId
            : (loaded.length > 1 ? loaded[1].evaluation.id : null);
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo cargar el historial.';
        });
      }
    }
  }

  Future<void> _open(_HistoryEntry entry) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EvaluationChecklistPage(
          evaluation: entry.evaluation,
          session: widget.session,
          client: widget.client,
          partLabel: widget.partLabel,
        ),
      ),
    );
    if (mounted) await _load();
  }

  String _percent(double? value) =>
      value == null ? 'Sin porcentaje' : '${value.toStringAsFixed(1)} %';

  String _state(String value) => switch (value) {
    'notStarted' => 'No iniciado',
    'starting' => 'En inicio',
    'progressing' => 'En progreso',
    'nearlyCompliant' => 'Casi conforme',
    'compliant' => 'Conforme',
    'notApplicable' => 'Sin ítems aplicables',
    _ => value,
  };

  String _date(DateTime date) => date.toLocal().toString().substring(0, 16);

  @override
  Widget build(BuildContext context) {
    final recent = entries
        .where((entry) => entry.evaluation.id == recentId)
        .firstOrNull;
    final previous = entries
        .where((entry) => entry.evaluation.id == previousId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('Historial · ${widget.partLabel}')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: _load, child: const Text('Reintentar')),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Evaluaciones ordenadas de la más reciente a la más antigua.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (entries.isEmpty)
                  const Text('No hay evaluaciones de esta norma.'),
                for (final entry in entries)
                  Card(
                    child: ListTile(
                      title: Text(
                        '${_date(entry.evaluation.createdAt)} · ${_percent(entry.score.percent)} · ${_state(entry.score.state)}',
                      ),
                      subtitle: Text(
                        '${entry.detail.evaluator} · ${entry.evaluation.status == 'finalized' ? 'Finalizada' : 'En curso'} · '
                        'C ${entry.count('C')} · P ${entry.count('P')} · NC ${entry.count('NC')} · NA ${entry.count('NA')}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(entry),
                    ),
                  ),
                if (entries.length > 1) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Comparar avance',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  DropdownButtonFormField<int>(
                    key: ValueKey('recent-$recentId'),
                    initialValue: recentId,
                    decoration: const InputDecoration(
                      labelText: 'Evaluación reciente',
                    ),
                    items: [
                      for (final entry in entries)
                        DropdownMenuItem(
                          value: entry.evaluation.id,
                          child: Text(
                            '${_date(entry.evaluation.createdAt)} · #${entry.evaluation.id}',
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() => recentId = id),
                  ),
                  DropdownButtonFormField<int>(
                    key: ValueKey('previous-$previousId'),
                    initialValue: previousId,
                    decoration: const InputDecoration(
                      labelText: 'Evaluación anterior',
                    ),
                    items: [
                      for (final entry in entries)
                        DropdownMenuItem(
                          value: entry.evaluation.id,
                          child: Text(
                            '${_date(entry.evaluation.createdAt)} · #${entry.evaluation.id}',
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() => previousId = id),
                  ),
                  if (recentId == previousId)
                    const Text('Elige dos evaluaciones distintas.')
                  else if (recent != null && previous != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Cumplimiento: ${_percent(previous.score.percent)} → ${_percent(recent.score.percent)}',
                    ),
                    Text(
                      'Cambio: ${recent.score.percent == null || previous.score.percent == null ? 'No comparable' : '${(recent.score.percent! - previous.score.percent!).toStringAsFixed(1)} puntos porcentuales'}',
                    ),
                    Text(
                      'Estado: ${_state(previous.score.state)} → ${_state(recent.score.state)}',
                    ),
                    for (final value in const ['C', 'P', 'NC', 'NA'])
                      Text(
                        '$value: ${previous.count(value)} → ${recent.count(value)}',
                      ),
                  ],
                ],
                if (entries.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    entries.first.score.notice,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
    );
  }
}

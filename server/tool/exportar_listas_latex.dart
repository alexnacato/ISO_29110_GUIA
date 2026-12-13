import 'dart:io';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/initial_checklists.dart';

/// Reproduce el catálogo documental a partir de la selección real del servicio.
void main() {
  final store = EvaluationStore.inMemory();
  try {
    installInitialChecklists(store);
    final buffer = StringBuffer(r'''
\documentclass[11pt,letterpaper]{article}
\input{comun}
\title{Listas vigentes para nuevas evaluaciones\\\large ISO-Guía 29110}
\author{Equipo del proyecto}
\date{Corte de trazabilidad: 13 de diciembre de 2026}
\begin{document}\maketitle\newpage\tableofcontents\newpage
Este documento se genera desde los datos y la selección del servicio. Las
versiones anteriores permanecen asociadas a sus evaluaciones. La selección de
una lista no demuestra cobertura completa ni aprobación normativa. Los valores
de fuente son los registrados en la aplicación y requieren verificación.
\bigskip
''');
    for (final list in store.currentChecklists()) {
      buffer.writeln('\\section{ISO/IEC ${_escape(list.partCode)}}');
      buffer.writeln(
        'Versión: \\texttt{${_escape(list.version)}}. '
        'Preguntas: ${list.itemCount}. '
        'Revisión interna: ${list.reviewedAt == null ? 'no registrada' : 'registrada; no equivale a cobertura completa'}.',
      );
      buffer.writeln(r'\begin{enumerate}[leftmargin=*]');
      for (final item in store.answers.itemsForVersion(list.id)) {
        buffer.writeln(
          '\\item \\textbf{${_escape(item.code)}} '
          '(${_escape(item.process)}). ${_escape(item.question)}\\\\ '
          '\\textit{Evidencia:} ${_escape(item.expectedEvidence)}. '
          '\\textit{Rol:} ${_escape(item.responsibleRole)}. '
          '\\textit{Fuente declarada:} ${_escape(item.source)}.',
        );
      }
      buffer.writeln(r'\end{enumerate}');
    }
    buffer.writeln(r'\end{document}');
    File('../docs/latex/listas_vigentes.tex')
        .writeAsStringSync(buffer.toString());
  } finally {
    store.close();
  }
}

String _escape(String input) => input.replaceAllMapped(
  RegExp(r'[\\{}%&_$#~^]'),
  (match) => switch (match[0]) {
    r'\' => r'\textbackslash{}',
    '{' => r'\{',
    '}' => r'\}',
    '%' => r'\%',
    '&' => r'\&',
    '_' => r'\_',
    r'$' => r'\$',
    '#' => r'\#',
    '~' => r'\textasciitilde{}',
    '^' => r'\textasciicircum{}',
    _ => match[0]!,
  },
);

import 'answer_store.dart';

/// Cuestionario orientativo independiente del marco ágil elegido.
List<ChecklistItemDraft> agileChecklistOriginal() {
  const rows = <(String, String, String, String)>[
    ('Contexto', '¿Se explicó por qué el enfoque ágil elegido es adecuado para el proyecto?', 'Registro de la elección del enfoque y sus límites', 'GP'),
    ('Objetivo', '¿El equipo y el cliente comparten una descripción del resultado que se busca?', 'Visión o acuerdo sobre el producto', 'GP'),
    ('Trabajo pendiente', '¿Se mantiene una lista priorizada de necesidades o mejoras?', 'Lista de trabajo con prioridades y fecha de actualización', 'AN'),
    ('Planificación', '¿El equipo acuerda qué trabajo abordará en el siguiente periodo?', 'Registro de planificación con trabajo seleccionado', 'GP'),
    ('Seguimiento', '¿El equipo identifica los obstáculos que impiden avanzar?', 'Tablero o registro de impedimentos y responsables', 'ET'),
    ('Cambios', '¿Los cambios de prioridad se comunican a las personas afectadas?', 'Historial de prioridades o acuerdo de cambio', 'GP'),
    ('Construcción', '¿Se comprueba el funcionamiento del producto a medida que evoluciona?', 'Resultados de pruebas asociados a los incrementos', 'PR'),
    ('Revisión', '¿El cliente puede revisar los avances y proporcionar observaciones?', 'Registro de demostración y comentarios recibidos', 'CL'),
    ('Mejora', '¿El equipo revisa su forma de trabajo y acuerda mejoras?', 'Registro de reflexión y acciones de mejora', 'ET'),
    ('Seguimiento', '¿Se verifica si las mejoras acordadas se llevaron a cabo?', 'Seguimiento de acciones con responsable y estado', 'GP'),
  ];
  return [
    for (var i = 0; i < rows.length; i++)
      ChecklistItemDraft(
        code: 'AGI-${(i + 1).toString().padLeft(2, '0')}',
        process: rows[i].$1,
        question: rows[i].$2,
        expectedEvidence: rows[i].$3,
        responsibleRole: rows[i].$4,
        source: 'Elaboración propia orientativa; alcance público ISO/IEC 29110-5-4:2025',
        sourceUrl: 'https://www.iso.org/standard/82668.html',
      ),
  ];
}

import 'answer_store.dart';
import 'official_sources.dart';

/// Criterios académicos orientativos; las páginas de catálogo no acreditan
/// cobertura completa ni equivalencia con cláusulas de los documentos ISO.
Map<String, List<ChecklistItemDraft>> otherChecklistsOriginal() {
  const data = <String, List<(String, String, String, String)>>{
    '29110-1-1': [
      ('Contexto', '¿Se registró cuántas personas integran la unidad que se desea evaluar?', 'Ficha de la unidad con cantidad y fecha', 'GP'),
      ('Contexto', '¿Se describió el producto o servicio incluido en el alcance de la unidad?', 'Descripción de alcance aprobada por el equipo', 'GP'),
      ('Perfil', '¿Se registraron las razones para escoger el perfil de trabajo?', 'Decisión documentada con razones de selección', 'LT'),
      ('Familia', '¿Se identificaron las partes de la familia útiles para el proyecto?', 'Relación de partes y uso previsto', 'AN'),
      ('Familia', '¿El equipo distingue entre especificación de perfil y guía de aplicación?', 'Nota de trabajo que explique la función de cada documento', 'LT'),
    ],
    '29110-1-2': [
      ('Vocabulario', '¿El proyecto reúne en un glosario los términos técnicos que utiliza?', 'Glosario del proyecto', 'AN'),
      ('Vocabulario', '¿El glosario identifica de dónde procede cada definición consultada?', 'Glosario con referencias bibliográficas', 'AN'),
      ('Uso', '¿Se verificó el uso consistente de los términos entre los documentos del proyecto?', 'Registro de revisión terminológica', 'LT'),
      ('Uso', '¿Las dudas sobre términos se registran con una decisión compartida?', 'Registro de dudas y acuerdos', 'ET'),
      ('Acceso', '¿Las personas participantes pueden consultar el glosario vigente?', 'Enlace compartido o copia accesible del glosario', 'GP'),
    ],
    '29110-2-1': [
      ('Marco', '¿Está identificado el contexto en que se utilizará el perfil?', 'Descripción de la organización y su proyecto', 'GP'),
      ('Perfil', '¿La documentación identifica el grupo y perfil elegidos?', 'Registro con nombre y referencia del perfil', 'LT'),
      ('Perfil', '¿Se conserva la referencia de la edición consultada?', 'Referencia bibliográfica de la especificación seleccionada', 'AN'),
      ('Aplicación', '¿Se identifican los procesos que el equipo planea aplicar?', 'Mapa de procesos seleccionado para el proyecto', 'LT'),
      ('Evaluación', '¿Se indica qué documentos permitirán revisar el uso del perfil?', 'Índice de evidencias por proceso', 'GP'),
    ],
    '29110-3-1': [
      ('Preparación', '¿La evaluación tiene un propósito documentado?', 'Declaración del propósito de evaluación', 'Evaluador'),
      ('Preparación', '¿Se definió qué unidad o proyecto será evaluado?', 'Alcance de evaluación documentado', 'Evaluador'),
      ('Preparación', '¿Se identificó el perfil que se utilizará como referencia?', 'Plan de evaluación con identificación del perfil', 'Evaluador'),
      ('Personas', '¿Se designó a quien coordinará la evaluación?', 'Registro de designación del responsable', 'GP'),
      ('Evidencia', '¿Cada valoración cuenta con evidencia que pueda localizarse?', 'Matriz de valoraciones y referencias de evidencia', 'Evaluador'),
      ('Resultados', '¿Se comunicaron los resultados y oportunidades de mejora?', 'Informe de resultados compartido', 'Evaluador'),
    ],
    '29110-3-2': [
      ('Alcance', '¿Se describió el alcance que la entidad desea presentar a certificación?', 'Declaración de alcance de la entidad', 'GP'),
      ('Preparación', '¿Está identificada la edición de referencia para la certificación?', 'Registro de norma y edición consultadas', 'LT'),
      ('Organismo', '¿Se consultó el alcance de acreditación del organismo considerado?', 'Consulta o comunicación sobre el alcance de acreditación', 'GP'),
      ('Evidencia', '¿Puede localizarse la documentación que respalda la evaluación?', 'Índice de documentación de la organización', 'ET'),
      ('Condiciones', '¿La entidad consultó las condiciones vigentes con el organismo certificador?', 'Comunicación o propuesta del organismo', 'GP'),
    ],
    '29110-4-1': [
      ('Contexto', '¿Se registró el tamaño de la entidad que empleará el perfil?', 'Ficha de caracterización con número de personas', 'GP'),
      ('Perfil', '¿Se identificó la especificación de perfil aplicable al proyecto?', 'Referencia de la especificación escogida', 'LT'),
      ('Proyecto', '¿Se documentó cómo se organizará la gestión del proyecto?', 'Descripción o plan de gestión del proyecto', 'GP'),
      ('Implementación', '¿Se documentó cómo se desarrollará el software?', 'Descripción del proceso de implementación', 'LT'),
      ('Ciclo de vida', '¿El equipo describió el ciclo de vida que empleará?', 'Descripción del ciclo de vida en el plan', 'LT'),
      ('Trazabilidad', '¿Se registraron las fuentes usadas para seleccionar los procesos?', 'Matriz de procesos con referencias consultadas', 'AN'),
    ],
    '29110-5-1-1': [
      ('Alcance', '¿Se registró por qué se eligió el Perfil de Entrada?', 'Nota de selección del perfil', 'GP'),
      ('Gestión', '¿El proyecto cuenta con un plan de trabajo?', 'Plan del proyecto', 'GP'),
      ('Gestión', '¿Se registra el avance de las tareas?', 'Bitácora o tablero de avance', 'GP'),
      ('Gestión', '¿Se documenta la aceptación de la entrega?', 'Acta o mensaje de aceptación', 'CL'),
      ('Implementación', '¿Se documentaron las necesidades del software?', 'Lista o especificación de requisitos', 'AN'),
      ('Implementación', '¿Se registraron los resultados de las pruebas?', 'Informe o registro de pruebas', 'PR'),
      ('Entrega', '¿Se identificó la versión de software entregada?', 'Identificador de versión y registro de entrega', 'LT'),
    ],
    '29110-5-1-3': [
      ('Contexto', '¿Se registraron las razones para explorar el Perfil Intermedio?', 'Evaluación de contexto y decisión del equipo', 'GP'),
      ('Organización', '¿Existe una relación de los proyectos que gestiona la entidad?', 'Inventario actualizado de proyectos', 'GP'),
      ('Seguimiento', '¿Puede consultarse el estado de cada proyecto?', 'Registro de seguimiento por proyecto', 'GP'),
      ('Recursos', '¿Se identifican las personas asignadas a los proyectos?', 'Asignación de personas por proyecto', 'LT'),
      ('Mejora', '¿Se documentan oportunidades de mejora compartidas entre proyectos?', 'Registro de oportunidades y acciones propuestas', 'ET'),
    ],
    '29110-5-1-4': [
      ('Dirección', '¿Se definieron objetivos de la organización?', 'Documento de objetivos organizacionales', 'GP'),
      ('Planificación', '¿Se revisa periódicamente el avance hacia los objetivos?', 'Registro de revisión de objetivos', 'GP'),
      ('Proyectos', '¿Se mantiene una visión conjunta de los proyectos?', 'Cartera o listado de proyectos', 'GP'),
      ('Indicadores', '¿La entidad ha definido información para observar sus resultados?', 'Definición de indicadores seleccionados', 'LT'),
      ('Mejora', '¿Las acciones de mejora tienen responsables asignados?', 'Registro de acciones con responsables', 'ET'),
    ],
    '29110-5-3': [
      ('Servicio', '¿Se describieron los servicios ofrecidos?', 'Descripción o catálogo de servicios', 'GP'),
      ('Servicio', '¿Se identificó a la persona responsable de cada servicio?', 'Relación de servicios y responsables', 'GP'),
      ('Acuerdos', '¿Se documentaron las condiciones acordadas con el cliente?', 'Acuerdo o propuesta de servicio aceptada', 'CL'),
      ('Operación', '¿Se registran las solicitudes o incidencias recibidas?', 'Registro de solicitudes e incidencias', 'ET'),
      ('Operación', '¿Se da seguimiento a la resolución de incidencias?', 'Historial de incidencias con estado', 'ET'),
      ('Mejora', '¿Se revisan los resultados de la prestación del servicio?', 'Informe o acta de revisión del servicio', 'GP'),
    ],
    '29110-5-6-1': [
      ('Contexto', '¿Se documentaron las necesidades que motivan el sistema?', 'Registro de necesidades de las personas interesadas', 'GP'),
      ('Planificación', '¿Se preparó un plan para realizar el sistema?', 'Plan del proyecto de sistema', 'GP'),
      ('Requisitos', '¿Se identificaron los requisitos del sistema?', 'Especificación de requisitos del sistema', 'AN'),
      ('Diseño', '¿Se describieron los elementos principales del sistema?', 'Descripción o diagrama de elementos', 'DIS'),
      ('Verificación', '¿Se registraron los resultados de las comprobaciones del sistema?', 'Registro de comprobaciones y resultados', 'ET'),
      ('Entrega', '¿Se identificó la configuración del sistema entregado?', 'Registro de configuración y entrega', 'LT'),
    ],
    '29110-5-6-2': [
      ('Alcance', '¿Se identificaron las personas interesadas en el sistema?', 'Relación de interesados', 'GP'),
      ('Necesidades', '¿Se registraron las necesidades de las personas interesadas?', 'Registro de necesidades y su origen', 'AN'),
      ('Requisitos', '¿Se identificaron los requisitos que debe satisfacer el sistema?', 'Especificación de requisitos del sistema', 'AN'),
      ('Diseño', '¿Se documentaron los elementos y relaciones principales del sistema?', 'Modelo o descripción de arquitectura del sistema', 'DIS'),
      ('Integración', '¿Se registró la integración de los elementos del sistema?', 'Registro de integración del sistema', 'ET'),
      ('Validación', '¿Se registraron los resultados de la validación con los interesados?', 'Resultado de validación o acta de revisión', 'CL'),
      ('Entrega', '¿Se conservan las instrucciones necesarias para utilizar el sistema?', 'Documentación de operación o uso', 'LT'),
    ],
  };
  return {
    for (final entry in data.entries)
      entry.key: [
        for (var i = 0; i < entry.value.length; i++)
          ChecklistItemDraft(
            code: 'ORI-${(i + 1).toString().padLeft(2, '0')}',
            process: entry.value[i].$1,
            question: entry.value[i].$2,
            expectedEvidence: entry.value[i].$3,
            responsibleRole: entry.value[i].$4,
            source: 'Pregunta académica orientativa; catálogo público ISO/IEC ${entry.key}',
            sourceUrl: officialSources[entry.key],
          ),
      ],
  };
}

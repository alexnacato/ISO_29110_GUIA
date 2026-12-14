import 'answer_store.dart';

const legacyBasicDraftVersion = 'preliminar-original-2026-12-12-v2';
const currentBasicDraftVersion = 'preliminar-original-2026-12-14-v3';

/// Preguntas orientativas originales para el contexto académico del Perfil Básico.
/// No se presentan como una transcripción ni como cobertura normativa exhaustiva.
List<ChecklistItemDraft> basicChecklistOriginal({bool legacy = false}) {
  const acceptanceIndex = 43; // BAS-44
  const rows = <(String, String, String, String)>[
    ('Planificación', '¿Se describió el resultado que el proyecto debe entregar?', 'Descripción acordada del producto y su alcance', 'GP'),
    ('Planificación', '¿Se identificaron las personas que necesitan participar en el proyecto?', 'Lista de participantes y funciones', 'GP'),
    ('Planificación', '¿Se registraron los entregables y sus fechas previstas?', 'Cronograma con entregables y fechas', 'GP'),
    ('Planificación', '¿Se estimó el esfuerzo necesario para realizar el trabajo?', 'Estimación de esfuerzo con sus supuestos', 'GP'),
    ('Planificación', '¿Se asignó una persona responsable a cada actividad principal?', 'Plan de actividades con responsables', 'GP'),
    ('Planificación', '¿Se registraron los recursos y herramientas necesarios?', 'Inventario o sección de recursos del plan', 'GP'),
    ('Planificación', '¿Se identificaron riesgos que puedan afectar el resultado?', 'Registro de riesgos y posibles respuestas', 'GP'),
    ('Planificación', '¿Se acordó con el cliente el plan de trabajo?', 'Acta o mensaje de aceptación del plan', 'GP'),
    ('Seguimiento', '¿El equipo registra periódicamente el trabajo realizado?', 'Bitácora o tablero de avance actualizado', 'GP'),
    ('Seguimiento', '¿Se compara el avance real con las fechas previstas?', 'Seguimiento con fechas previstas y reales', 'GP'),
    ('Seguimiento', '¿Se registran los problemas que afectan al proyecto?', 'Lista de problemas con estado y responsable', 'GP'),
    ('Seguimiento', '¿Se asignan acciones cuando el avance se desvía del plan?', 'Registro de acciones y seguimiento', 'GP'),
    ('Seguimiento', '¿Se evalúa el efecto de los cambios solicitados y se registra su estado?', 'Solicitud de cambio con análisis, estado y decisión', 'GP'),
    ('Seguimiento', '¿Se comunica al cliente el estado y las decisiones relevantes?', 'Actas o comunicaciones de seguimiento', 'GP'),
    ('Configuración', '¿Se dispone de un lugar común para guardar los productos del proyecto?', 'Repositorio accesible con estructura documentada', 'ET'),
    ('Configuración', '¿Se pueden identificar las versiones de los productos entregables?', 'Historial de versiones o etiquetas de entrega', 'ET'),
    ('Configuración', '¿Se hacen respaldos periódicos de la información del proyecto?', 'Registro de fechas de respaldo y ubicación de las copias', 'ET'),
    ('Cierre', '¿Se revisó con el cliente si los entregables acordados fueron recibidos?', 'Registro de revisión o aceptación de entrega', 'GP'),
    ('Cierre', '¿Se registraron los asuntos que quedan abiertos al finalizar?', 'Lista de pendientes y responsables', 'GP'),
    ('Cierre', '¿El equipo documentó lo aprendido durante el proyecto?', 'Acta de retrospectiva o lecciones aprendidas', 'GP'),
    ('Inicio de implementación', '¿El equipo técnico revisó el alcance antes de implementar?', 'Registro de revisión técnica del alcance', 'LT'),
    ('Inicio de implementación', '¿Está preparado el entorno necesario para desarrollar el producto?', 'Instrucciones de instalación y configuración del entorno', 'PR'),
    ('Requisitos', '¿Se registraron las necesidades que debe satisfacer el software?', 'Documento o lista de requisitos identificados', 'AN'),
    ('Requisitos', '¿Cada requisito tiene una identificación que permita localizarlo?', 'Lista de requisitos con identificadores', 'AN'),
    ('Requisitos', '¿Se verificaron los requisitos y se validaron con el cliente?', 'Resultado de verificación y constancia de validación del cliente', 'AN'),
    ('Requisitos', '¿Se definió cómo comprobar al menos cada requisito evaluable?', 'Criterios de aceptación vinculados a requisitos', 'AN'),
    ('Requisitos', '¿Se registran las modificaciones de los requisitos y su decisión?', 'Historial de cambios de requisitos', 'AN'),
    ('Diseño', '¿Se describieron las partes principales de la solución?', 'Diagrama o descripción de componentes', 'DIS'),
    ('Diseño', '¿Se documentaron las conexiones entre los componentes?', 'Diagrama o descripción de interfaces', 'DIS'),
    ('Diseño', '¿Se describieron los datos que necesita manejar el sistema?', 'Modelo de datos o descripción de estructuras', 'DIS'),
    ('Diseño', '¿Se relacionó el diseño con los requisitos que atiende?', 'Matriz de relación entre requisitos y componentes', 'DIS'),
    ('Diseño', '¿Se revisó el diseño antes de su construcción?', 'Registro de revisión y observaciones resueltas', 'LT'),
    ('Construcción', '¿El código desarrollado se conserva en el repositorio del proyecto?', 'Repositorio con historial de cambios', 'PR'),
    ('Construcción', '¿Se comprobó el funcionamiento de las unidades construidas?', 'Resultados de pruebas de unidades o componentes', 'PR'),
    ('Construcción', '¿Se registran y atienden los defectos encontrados?', 'Lista de defectos con estado y correcciones', 'PR'),
    ('Integración', '¿Se comprobó que los componentes funcionan al integrarse?', 'Resultado de pruebas de integración', 'ET'),
    ('Integración', '¿Se evaluó el producto frente a los criterios de aceptación?', 'Resultados de pruebas vinculados a criterios', 'ET'),
    ('Integración', '¿Se volvieron a comprobar las correcciones realizadas?', 'Registro de repetición de pruebas tras corregir defectos', 'ET'),
    ('Entrega', '¿Se prepararon instrucciones para utilizar o instalar el producto?', 'Manual de usuario o instrucciones de instalación', 'ET'),
    ('Entrega', '¿Se identificó la versión entregada y se registró su recepción?', 'Identificador de versión y acta o mensaje de recepción', 'GP'),
    ('Planificación', '¿Se revisó el enunciado del trabajo con las personas responsables?', 'Enunciado del trabajo con constancia de revisión', 'GP'),
    ('Planificación', '¿Se acordaron con el cliente las instrucciones para entregar el producto?', 'Plan o acuerdo que describa la entrega y su aceptación', 'GP'),
    ('Seguimiento', '¿Se conservan las decisiones tomadas en reuniones de seguimiento?', 'Actas de reunión con acuerdos y participantes', 'GP'),
    ('Cierre', '¿El cliente formalizó la aceptación del producto al cerrar el proyecto?', 'Acta de aceptación firmada o aceptación formal equivalente', 'CL'),
    ('Inicio de implementación', '¿El equipo revisó el plan del proyecto antes de iniciar la implementación?', 'Acta o registro de revisión del plan', 'LT'),
    ('Diseño', '¿Se documentó el diseño detallado de los componentes?', 'Diseño detallado de componentes y sus relaciones', 'DIS'),
    ('Entrega', '¿La entrega incluye información para mantener la versión suministrada?', 'Documento de mantenimiento asociado a la versión entregada', 'LT'),
  ];
  return [
    for (var i = 0; i < rows.length; i++)
      ChecklistItemDraft(
        code: 'BAS-${(i + 1).toString().padLeft(2, '0')}',
        process: rows[i].$1,
        question: rows[i].$2,
        expectedEvidence: rows[i].$3,
        responsibleRole: !legacy && i == acceptanceIndex
            ? 'GP, CL'
            : rows[i].$4,
        source: 'Elaboración propia orientativa; alcance público ISO/IEC 29110-5-1-2:2025',
        sourceUrl: 'https://www.iso.org/standard/82669.html',
        criteria: !legacy && i == acceptanceIndex
            ? const {
                AnswerValue.c: 'El cliente aceptó formalmente la entrega. GP verifica que el acta o mensaje identifique la entrega y su aceptación.',
                AnswerValue.p: 'Hay constancia de revisión o recepción, pero aún falta la aceptación formal o identificar la entrega en el registro.',
                AnswerValue.nc: 'La aceptación aplica al corte y no hay constancia de que el cliente la haya realizado.',
              }
            : const {},
      ),
  ];
}

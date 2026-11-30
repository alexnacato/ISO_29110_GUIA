# Plan de trabajo, entregables y cronograma

- **Estado:** propuesta para revisión del equipo; no es un acta ni un plan aprobado.
- **Fuente de alcance:** `Guia_Actividad_ISO_29110_ESPE.pdf` y `Guia_Proyecto_Final_ISO-29110.md`, conservados fuera del repositorio.
- **Tiempo:** D1–D14 son jornadas internas relativas. No representan fechas oficiales de Moodle. Leidy convertirá esta secuencia en fechas y estimaciones después de confirmar la disponibilidad de los cuatro.

## Estado comprobado al preparar esta propuesta (29 de noviembre de 2026)

- `main` contiene el README inicial y `.gitignore`.
- La rama `chore/flutter-web-scaffold` contiene el esqueleto Flutter Web. Debe integrarse por Pull Request.
- Aún no existen catálogo funcional, listas completas, evaluaciones persistentes, tablero, reportes, administración ni entregables finales. El prototipo de la carpeta anterior es material de referencia; se incorporará por tareas revisadas, sin copiarlo entero.

## Qué exige la rúbrica

| Criterio | Peso | Condición verificable para el nivel excelente | Evidencia y revisión |
|---|---:|---|---|
| M1–M2: biblioteca y fichas | 20 % | Las **14 partes individuales** de la Tabla 6 tienen ficha con código, título, edición, propósito, introducción, audiencia, perfiles, contenido y relaciones; hay paráfrasis propia, cita, buscador y mapa navegable. La última fila de la tabla contiene dos partes. | Datos de catálogo y app; Ariel verifica fuentes, Jerson navega las 14 fichas. |
| M3: acceso | 10 % | Cada ficha tiene enlace funcional a fuente oficial o copia institucional autorizada y muestra si el acceso es gratuito, de pago o institucional. | Registro fechado de 14 enlaces; Jerson ejecuta la prueba. No se redistribuyen PDF protegidos. |
| M4: listas | 20 % | Cada parte tiene lista; las partes distintas de 5-1-2 tienen al menos cinco ítems. La guía del Perfil Básico cubre sus tareas aplicables. Se guardan C, P, NC y NA, evidencia adjunta como archivo o enlace, responsable, fecha, observación e historial de evaluaciones. | Datos revisados, evaluación guardada y reabierta, casos de prueba y evidencias reales. |
| M5: tablero | 15 % | Se aplica `((C + 0,5 × P) / (T − NA)) × 100`, con estados y gráficos claros por norma, proceso y organización; se muestran brechas NC/P y acciones. | Pruebas automatizadas de fórmula, límites, sin respuestas y todos NA; comparación con una evaluación conocida. |
| M6–M7: reportes y administración | 10 % | Se exporta PDF o planilla desde datos guardados; se gestionan normas, apartados, ítems y usuarios desde la app, con permisos efectivos de administrador, evaluador y consultor. El contenido nuevo se registra sin recompilar. | Reporte generado por la app y pruebas de acciones permitidas y prohibidas. |
| Calidad técnica | 10 % | Presentación, negocio y datos separados; pruebas automatizadas; README, instalación reproducible y commits reales de los cuatro. Se verifican usabilidad, persistencia, seguridad, rendimiento, portabilidad y accesibilidad de RNF-01–RNF-07. | Código, resultados de análisis/pruebas, manual técnico e historial Git. |
| Evidencias ISO/IEC 29110 | 10 % | Productos GP.1–GP.4 e IS.1–IS.6 completos y coherentes con lo que ocurrió. | Documentos fechados, revisados y vinculados a requisitos, commits, pruebas y cambios. |
| Presentación | 5 % | Demostración fluida de diez minutos y participación de los cuatro con respuestas fundamentadas. | Presentación, guion, ensayo cronometrado y sistema operativo. |

**Regla de contenido:** cada dato de una norma debe indicar fuente y fecha de consulta. Si una parte es de pago y no hay acceso autorizado, se registra la limitación y se solicita acceso al docente o biblioteca; no se inventan cláusulas ni se copian documentos protegidos. La edición y el tipo de acceso se comprueban antes de aprobar una ficha.

## Los siete entregables finales

| N.º | Entregable de la guía | Dónde se prepara | Responsable de integrar y comprobación |
|---:|---|---|---|
| 1 | Código completo en GitHub con commits de todos | `app/`, `docs/`, README y PR | Leidy verifica historial; cada persona hace commits propios con cambios reales. |
| 2 | Sistema instalado o desplegado con usuario de prueba | Código, configuración y `entrega/02_sistema.md` | Alexander despliega; Ariel reproduce instalación; Jerson prueba acceso. La contraseña de prueba se entrega al docente por un canal privado. |
| 3 | Informe técnico APA 7 en PDF | Fuente editable en `docs/informe/`; PDF en `entrega/` | Leidy integra; Ariel, Alexander y Jerson aportan requisitos, diseño, implementación y pruebas. Incluye referencias, declaración de uso de IA y el formato indicado por la guía: Times New Roman 12, interlineado 1,5 y sangría 1,27 cm. |
| 4 | Carpeta o ZIP de evidencias GP/IS | `docs/evidencias/GP/`, `docs/evidencias/IS/`, paquete en `entrega/` | Leidy ordena; cada responsable produce registros reales. |
| 5 | Manual de usuario y manual técnico en PDF | Fuentes en `docs/manuales/`; PDF en `entrega/` | Jerson guía de uso; Alexander instalación; Ariel revisión técnica. |
| 6 | Reporte de evaluación de ejemplo generado por el sistema | Archivo exportado en `entrega/` | Alexander implementa; Jerson contrasta respuestas, porcentajes y fecha con el tablero. |
| 7 | Presentación y demostración en vivo de diez minutos | Diapositivas y guion en `entrega/` | Los cuatro preparan y ensayan su segmento. |

Los PDF y ZIP finales se generan después de terminar y revisar las fuentes editables. No se escriben resultados de pruebas, reuniones o aceptación antes de ejecutarlas.

## Responsabilidades y aportes al repositorio

| Integrante y roles | Trabajo propio | Archivos o resultados que añade | Ramas de tarea propuestas | Quién revisa |
|---|---|---|---|---|
| **Alexander Ñacato — DIS, PR** | Diseñar arquitectura, pantallas, entidades y persistencia; implementar M1–M7 en Flutter Web; pruebas de código, despliegue y manual técnico. | `docs/diseno_software.md`, `app/lib/`, `app/test/`, configuración de despliegue y `docs/manuales/manual_tecnico.md`. | `docs/software-design`, `feat/catalog`, `feat/evaluations`, `feat/dashboard`, `feat/reports`, `feat/admin`. | Ariel revisa técnica; Jerson prueba uso. |
| **Leidy Saraguro — GP, ET** | Acordar alcance, estimaciones, calendario, riesgos, versiones; registrar reuniones, avance plan/real y cambios; integrar informe y entrega. Investigar cuatro partes de la Tabla 6. | `docs/enunciado.md`, `docs/plan_proyecto.md`, `docs/evidencias/GP/`, borradores de 1-1, 1-2, 2-1 y 3-2 en `docs/catalogo/`, `docs/informe/`, `entrega/`. | `docs/project-plan`, `docs/catalog-foundations`, `docs/progress-control`, `docs/final-delivery`. | Jerson valida alcance; Ariel revisa fuentes; Alexander revisa reproducibilidad. |
| **Jerson Llumiquinga — CL, ET** | Expresar necesidades y validar requisitos como cliente interno; investigar cuatro partes; redactar casos, ejecutar pruebas, manual de usuario y aceptación tras demostración real. | `docs/evidencias/IS/validacion_requisitos.md`, borradores de 3-1, 5-3, 5-6-1 y 5-6-2, casos y resultados en `docs/evidencias/IS/`, `docs/manuales/manual_usuario.md`, acta de aceptación en `docs/evidencias/GP/`. | `docs/client-validation`, `docs/catalog-systems`, `test/catalog`, `test/evaluation-flow`, `docs/acceptance`. | Ariel revisa el contenido de Jerson; Alexander corrige defectos; Leidy registra decisiones. |
| **Ariel Llumiquinga — LT, AN** | Especificar RF/RNF y criterios; mantener trazabilidad; verificar las 14 fuentes y revisar diseño, cálculo, seguridad y datos. Investigar seis partes. | `docs/requisitos.md`, `docs/trazabilidad.md`, `docs/catalogo/fuentes.md`, borradores de 4-1, 5-1-1, 5-1-2, 5-1-3, 5-1-4 y 5-4; revisiones en `docs/evidencias/IS/`. | `docs/requirements`, `docs/catalog-sources`, `docs/catalog-profiles`, `test/calculation-review`. | Jerson valida requisitos; Leidy revisa registro; Alexander contrasta viabilidad. |

Los archivos de contenido se dividen por **código de parte**, nunca por nombre de integrante. Después de revisar los borradores, Alexander integra los datos aprobados en `app/assets/` mediante archivos separados por parte para evitar conflictos. El reparto 4 + 4 + 6 cubre las 14 partes individuales. Cada integrante conserva sus commits y participa en la exposición.

## Estructura prevista, creada conforme avance cada tarea

```text
app/
  lib/                  interfaz, reglas de evaluación y acceso a datos
  assets/               fichas y listas aprobadas, separadas por parte
  test/                 pruebas de cálculo, datos y widgets necesarios
docs/
  ROADMAP.md            esta propuesta
  enunciado.md          necesidad, alcance y aceptación
  plan_proyecto.md      estimaciones, riesgos, cronograma y seguimiento
  requisitos.md         RF/RNF y criterios de aceptación
  trazabilidad.md       requisito → pantalla/dato → prueba
  diseno_software.md    arquitectura, entidades, seguridad y despliegue
  catalogo/             fuentes y borradores por código de parte
  evidencias/GP/        actas, avances, cambios, respaldo y aceptación
  evidencias/IS/        validación, revisiones y pruebas reales
  informe/              fuente editable del informe APA 7
  manuales/             fuentes editables de los dos manuales
entrega/                siete elementos finales verificados
```

## Cronograma relativo D1–D14

Las tareas de una misma jornada pueden avanzar en paralelo si tocan archivos distintos. Cada cierre exige un resultado visible, revisor y enlace a PR, prueba o evidencia. Leidy añade fecha, horas estimadas y horas reales tras consultar la disponibilidad del equipo.

| Jornada | Alexander | Leidy | Jerson | Ariel | Salida comprobable |
|---|---|---|---|---|---|
| **D1** | Termina PR del esqueleto Flutter y registra el estado técnico real. | Reunión inicial real; confirma disponibilidad, roles, alcance y riesgos. | Expresa necesidades y escenario de evaluación. | Lee guía y bosqueja RF/RNF. | Acceso Git para cuatro, acta real y tablero de tareas. |
| **D2** | Dibuja flujo y opciones de datos, sin cerrar diseño antes de validar requisitos. | Redacta enunciado, plan, estimaciones y calendario con fechas relativas. | Revisa RF/RNF y deja decisión fechada como CL. | Cierra requisitos y criterios verificables; inicia trazabilidad. | Enunciado y requisitos revisados; plan base aprobado o con observaciones. |
| **D3** | Decide con Ariel arquitectura de tres capas y alternativa de persistencia/autenticación. | Investiga sus cuatro partes y registra fuente, edición y acceso. | Investiga sus cuatro partes; prepara casos de navegación. | Investiga sus seis partes y verifica fuentes oficiales. | Diseño inicial y registro de las 14 partes en revisión. |
| **D4** | Define formato de datos para fichas e ítems y diseño de navegación. | Comprueba riesgos, recursos y avance plan/real. | Prueba enlaces y claridad de fichas disponibles; registra resultados. | Cierra revisión de código, edición, enlace y acceso de las 14 partes; revisa diseño. | Decisión técnica documentada y matriz de 14 fuentes; solicitudes de acceso pendientes visibles. |
| **D5** | Implementa M1: índice, grupos, búsqueda y mapa navegable. | Redacta borradores de fichas y listas de sus cuatro partes. | Redacta borradores de sus cuatro partes; casos de catálogo. | Redacta fichas/listas de sus seis partes y revisa borradores ajenos. | Catálogo navegable y contenido inicial con fuentes. |
| **D6** | Implementa M2–M3: ficha completa y enlace oficial con tipo de acceso. | Completa sus borradores y reporta avance real. | Ejecuta pruebas de las 14 fichas y enlaces cuando estén cargados. | Revisa contenido final y trazabilidad de M1–M3. | Hito M1–M3: 14 fichas y enlaces probados o defectos registrados. |
| **D7** | Implementa creación de organización/evaluación y persistencia de respuestas. | Comprueba cobertura de las 14 listas y registra faltantes. | Prepara y ejecuta casos de guardar, cerrar y reabrir. | Completa tareas aplicables de 5-1-2 y revisa los ítems de las demás partes. | Datos y listas revisados; primer flujo de evaluación persistente. |
| **D8** | Completa M4: C/P/NC/NA, evidencias, observación, fecha y responsable; añade pruebas. | Registra comparación plan/real y cambios. | Prueba las cuatro respuestas y reapertura; registra fallos. | Verifica identificadores únicos, fuentes y requisito de evidencia. | Hito M4: evaluación real guardada y reabierta, con cobertura de 14 listas. |
| **D9** | Implementa fórmula y estados con pruebas de límites y casos especiales. | Actualiza riesgos y acciones correctivas. | Calcula manualmente casos conocidos y compara. | Revisa fórmula, agregación y trazabilidad. | Cálculo reproducible y resultados de prueba. |
| **D10** | Completa M5: tablero, gráficos, brechas NC/P y acciones. | Audita avance contra los ocho criterios de rúbrica. | Prueba tablero contra respuestas guardadas. | Revisa legibilidad, accesibilidad y consistencia de resultados. | Hito M5: tablero coherente y brechas visibles. |
| **D11** | Implementa M6: exportación desde evaluación guardada. | Redacta informe técnico con resultados ya comprobados. | Contrasta reporte exportado con tablero y redacta manual de usuario. | Revisa citas, datos del reporte y manual técnico. | Archivo PDF o planilla generado por la app. |
| **D12** | Completa M7: administración, autenticación y permisos; despliega versión candidata. | Ordena evidencias GP/IS y versión candidata. | Prueba permisos con tres cuentas y registra resultados. | Revisa seguridad, instalación y arquitectura final. | Hito M6–M7: reporte, tres permisos probados y URL o instalación reproducible. |
| **D13** | Corrige defectos e integra pruebas; prepara manual técnico. | Integra informe APA 7, manuales y paquete de evidencias. | Ejecuta aceptación sobre versión candidata y comunica defectos. | Revisa trazabilidad RF/RNF → código → prueba, fuentes y documentos. | Versión candidata, informe de pruebas y evaluación de ejemplo exportada. |
| **D14** | Corrige defectos de cierre y entrega versión identificada. | Verifica los siete entregables y el historial de cuatro autores. | Repite casos corregidos y registra aceptación, reservas o rechazo reales. | Revisión técnica final y apoyo en defensa. | Entrega completa y ensayo cronometrado de diez minutos. |

### Puertas de salida

1. **Tras D2:** requisitos validados por Jerson; los cambios se incorporan antes de cerrar el diseño. Leidy registra estimaciones de horas, capacidad y fechas internas según disponibilidad real.
2. **Tras D4:** 14 fuentes y tipos de acceso revisados; decisión de persistencia y autenticación documentada. Un dato de pago no verificado permanece bloqueado.
3. **Tras D6:** M1–M3 muestran 14 partes, sus citas y enlaces; Jerson registra pruebas reales.
4. **Tras D8:** M4 guarda y reabre respuestas y evidencias; las listas cubren lo exigido por la guía.
5. **Tras D10:** M5 coincide con cálculos manuales y pruebas automatizadas; todos NA y cero respuestas se manejan sin división entre cero.
6. **Tras D12:** M6 genera archivo real; M7 impide acciones no autorizadas; la versión candidata abre en otro equipo.
7. **Tras D14:** se abren los siete entregables, la exposición dura diez minutos y el historial acredita aportes reales de los cuatro.

Si un hito no se cumple, Leidy registra causa, impacto, acción y nuevo orden. No se marca como terminado por existir solo un borrador.

## Evidencias GP e IS que deben nacer durante el trabajo

| Actividad | Registro concreto | Responsable principal |
|---|---|---|
| GP.1 | Enunciado revisado con CL, plan, roles, tareas, estimaciones, riesgos y estrategia Git. | Leidy; Jerson valida alcance. |
| GP.2 | Actas de seguimiento, reportes de avance y respaldo del repositorio. | Leidy, con datos de todos. |
| GP.3 | Plan/real, acciones correctivas y solicitudes de cambio con decisión del CL. | Leidy; Jerson decide cambios de alcance. |
| GP.4 | Configuración entregada y acta de aceptación tras demostración real. | Leidy y Jerson. |
| IS.1 | Registro de revisión del plan antes de implementar. | Ariel y equipo. |
| IS.2 | Especificación de requisitos y validación fechada del CL. | Ariel y Jerson. |
| IS.3 | Diseño y matriz de trazabilidad revisados. | Alexander y Ariel. |
| IS.4 | Código, pruebas unitarias y resultados ejecutados. | Alexander. |
| IS.5 | Casos, pasos y resultados de integración, defectos y repetición. | Jerson con Alexander y Ariel. |
| IS.6 | Versión identificada, manuales e instrucciones de mantenimiento. | Alexander, Ariel y Leidy. |

Cada acta o resultado debe indicar fecha real, versión, participantes, esperado/observado cuando aplique y enlace al requisito, PR o archivo. Nadie registra firmas, aprobaciones o pruebas por otra persona.

## Siguiente paso operativo

1. Integrar la PR `chore/flutter-web-scaffold` en `main`.
2. Invitar a Leidy, Jerson y Ariel si aún no tienen acceso; cada uno acepta y clona con su propia cuenta.
3. Leidy abre `docs/project-plan` y registra disponibilidad, estimaciones, riesgos y primera reunión **después de realizarla**. Ariel abre `docs/requirements`; Jerson revisa ese documento en `docs/client-validation` cuando exista.
4. Alexander prepara `docs/software-design` tras la validación de requisitos. El catálogo funcional comienza en `feat/catalog` cuando las fuentes y el formato de datos estén revisados.

**Convención Git:** `docs/`, `feat/`, `test/`, `fix/` y `chore/` por tarea. Mensajes en inglés, por ejemplo `docs(plan): define schedule and risks` o `feat(catalog): add standard search`. Para las PR de contenido y funciones se pide un revisor distinto del autor; la PR inicial del esqueleto puede integrarse por el propietario tras revisarla. Se conservan los commits individuales mediante **Merge pull request**.

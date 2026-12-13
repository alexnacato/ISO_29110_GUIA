# Matriz de trazabilidad: requisitos, aplicación y verificación

**Corte:** 13 de diciembre de 2026, aplicación de la rama `feat/listas-evidencias-admin` en el commit `d671ae2`. Los cambios documentales posteriores no alteran ese código. **Alcance:** relación de la especificación de [requisitos](requisitos.md) con componentes, pruebas y restricciones conocidas. «Parcial» indica que hay una función observable y quedan criterios por verificar o implementar; «comprobado en pruebas» se limita a los casos indicados, no significa aceptación completa del requisito. El estado «Validado» del documento de requisitos se refiere a la validación de la especificación, no a la aceptación de su implementación.

| Requisito / origen | Interfaz → implementación | Prueba o evidencia | Estado y diferencia conocida |
|---|---|---|---|
| RF-01 / M1, RD-01: partes agrupadas | `app/lib/catalog/catalog_page.dart` → `app/lib/catalog/catalog.dart` y `app/assets/parts/` | `app/test/catalog_page_test.dart`, `catalog_data_test.dart` | Parcial: 14 partes iniciales y agrupación comprobadas; altas administrativas no actualizan automáticamente esta biblioteca estática (CA-01.5). |
| RF-02 / M2, RD-02--03: fichas y fuentes | `app/lib/catalog/catalog_part_page.dart` → datos de `app/assets/parts/` | `app/test/catalog_part_details_test.dart`, `catalog_data_test.dart` | Parcial: se comprueban carga y estados; el contenido y la cobertura de todas las fichas requieren revisión humana. |
| RF-03 / M1: mapa | `app/lib/catalog/family_map_page.dart` → catálogo de Flutter | `app/test/family_map_test.dart` | Parcial: navegación y 14 partes iniciales comprobadas; no se ha demostrado actualización dinámica desde administración. |
| RF-04 / M3: consultar fuente oficial | `app/lib/catalog/catalog_part_page.dart` → enlaces de fichas | `app/test/catalog_part_details_test.dart` | Parcial: se comprueban enlaces y validación de URL en datos de prueba; acceso real depende de la fuente y de permisos. |
| RF-16 / M1: buscar partes | `catalog_page.dart` → `catalog.dart` | `app/test/catalog_page_test.dart`, `catalog_data_test.dart` | Comprobado en pruebas para búsquedas, categorías y tildes; no implica que se hayan probado todos los datos y navegadores. |
| RF-05 / M4: organizaciones | `app/lib/evaluation/evaluation_home_page.dart` → `server/lib/evaluation_api.dart`, `evaluation_store.dart` | `app/test/evaluation_home_test.dart`, `server/test/evaluation_store_test.dart` | Parcial: creación, persistencia y selección comprobadas; comparar edición y demás criterios con la especificación. |
| RF-06 / M4, RD-04--05: listas | `evaluation_home_page.dart`, `evaluation_checklist_page.dart` → `initial_checklists.dart`, `evaluation_store.dart` | `server/test/initial_checklists_test.dart`, `evaluation_api_test.dart`; [selección de listas](catalogo/seleccion_listas_evaluacion.md); [listas vigentes PDF](latex/listas_vigentes.pdf) | Parcial: una lista por cada una de 14 partes; 129 ítems en total, 47 del Perfil Básico. No está demostrado RD-05.1: todas las tareas normativas. Etiquetas de tema no siempre son procesos reales. |
| RF-07 / M4, RN-01: C, P, NC y NA | `evaluation_checklist_page.dart` → `server/lib/answer_api.dart`, `answer_store.dart`, `answer_value.dart` | `server/test/answer_store_test.dart`, `answer_api_test.dart`; `app/test/evaluation_checklist_test.dart` | Comprobados en pruebas: valores, guardado, historial y bloqueo tras cierre. La cobertura no sustituye aceptación de todos los criterios. |
| RF-08 / M4: evidencias | `evaluation_checklist_page.dart`, `evaluation_client.dart` → `server/lib/answer_api.dart`, `answer_store.dart` | `server/test/answer_api_test.dart`, `integration_workflow_test.dart`; `app/test/attachment_client_test.dart` | Parcial: archivos hasta 5 MB y un enlace por respuesta; pendientes límite y formatos de CA-08, descripción por evidencia, eliminación y varios enlaces. El selector real del navegador no queda probado por la prueba de cliente. |
| RF-09 / M5, RN-02--03, RN-07--08: cálculo | `app/lib/dashboard/dashboard_page.dart` → `server/lib/score.dart`, `score_service.dart`, `score_api.dart` | `server/test/score_test.dart`, `score_service_test.dart`; `app/test/dashboard_page_test.dart` | Parcial: fórmula y promedio comprobados en datos de prueba. El campo de agrupación puede contener temas y no siempre representa procesos reales (RN-07). |
| RF-10 / M5, RN-04--06: estados | `evaluation_checklist_page.dart`, `dashboard_page.dart` → `server/lib/score.dart` | `server/test/score_test.dart` | Comprobados en pruebas: límites sin redondeo y condición de evidencia; aceptación visual y criterios restantes por comprobar. |
| RF-11 / M5: tablero | `app/lib/dashboard/dashboard_page.dart` → `server/lib/score_api.dart`, `score_service.dart` | `app/test/dashboard_page_test.dart`, `server/test/integration_workflow_test.dart` | Parcial: indicadores y brechas comprobados con datos de prueba; no se demuestra cada criterio de gráficos, accesibilidad ni procesos reales. |
| RF-12 / M5, RN-09: brechas | `dashboard_page.dart` → `score_api.dart`, `score_service.dart` | `server/test/integration_workflow_test.dart`, `app/test/dashboard_page_test.dart` | Parcial: se muestran brechas y acciones; faltan filtros por norma, proceso y valor. |
| RF-13 / M6: reportes | `evaluation_checklist_page.dart` → `server/lib/report_api.dart` | `server/test/report_api_test.dart`, `integration_workflow_test.dart` | Parcial: se exporta CSV por evaluación; faltan PDF/XLSX y reporte consolidado exigidos en CA-13. El PDF de esta documentación no es un reporte generado por la aplicación. |
| RF-14 / M5, RN-10--11: historial | `evaluation_home_page.dart` → `evaluation_api.dart`, `evaluation_store.dart`, `answer_store.dart` | `server/test/evaluation_api_test.dart`, `evaluation_store_test.dart`; `app/test/evaluation_home_test.dart` | Parcial: versiones, evaluador y porcentaje se conservan; comparación detallada entre evaluaciones (CA-14.3) no demostrada. |
| RF-15 / M7: administración y roles | `app/lib/admin/catalog_admin_page.dart`, `user_admin_page.dart` → `server/lib/catalog_admin_api.dart`, `user_api.dart`, `auth_store.dart` | `server/test/catalog_admin_api_test.dart`, `user_api_test.dart`; `app/test/catalog_admin_test.dart`, `user_admin_test.dart` | Parcial: usuarios y creación versionada comprobados; familia y biblioteca dinámica, edición/eliminación completas y demás criterios no están demostrados. |

## Reglas, preguntas y conservación del historial

- Fórmula RN-03: `(C + 0,5 × P) / (T − NA) × 100`; las respuestas pendientes permanecen en `T`, NA se excluye y no se divide si todos son NA. Implementación: `server/lib/score.dart`; pruebas: `server/test/score_test.dart`.
- Las listas activas se seleccionan en `server/lib/evaluation_store.dart` a partir de los datos instalados por `server/lib/initial_checklists.dart`. La exportación reproducible `server/tool/exportar_listas_latex.dart` genera `docs/latex/listas_vigentes.tex` desde esas mismas funciones. El número y texto de los ítems del PDF corresponden al conjunto inicial de la aplicación; una base con contenido administrativo adicional debe contrastarse por separado.
- La lista activa 5-1-2 tiene identificadores propios `BAS-01` a `BAS-47`, definidos en `server/lib/basic_checklist_original.dart`. La relación de temas de la guía con códigos está en [trazabilidad de la tabla 7](catalogo/trazabilidad_tabla7.md). Es una relación académica por temas, no una matriz verificada de todas las tareas de ISO.
- Cada evaluación guarda el identificador de versión de la lista; las versiones previas no se reescriben. Ver `server/test/evaluation_api_test.dart` y `evaluation_store_test.dart`. El documento `latex/listas_originales.pdf` conserva borradores de diciembre y no representa necesariamente las listas activas en todas las partes.

## Registro de verificación y límites

Sobre el código `d671ae2` se ejecutaron el 13 de diciembre de 2026 `dart test` (28 pruebas), `flutter test --no-pub` (35 pruebas), `dart analyze`, `flutter analyze --no-pub` y `flutter build web --no-pub`, con resultados satisfactorios. Son pruebas locales automatizadas; no equivalen a aceptación, prueba manual completa en navegador ni instalación en otro equipo. El detalle histórico del flujo del servicio está en [prueba de integración](evidencias/IS/prueba_integracion_local.md).

DP-01 aún requiere decisión formal sobre catálogo público: [solicitud de cambio](evidencias/GP/solicitud_cambio_acceso_publico.md). Los puntos abiertos de revisión se mantienen en [seguimiento del PR](evidencias/GP/seguimiento_revision_pr60.md). Falta contraste humano tarea por tarea con acceso autorizado a los textos normativos: véanse [contraste documental](catalogo/contraste_fuentes_normativas_2026-12-11.md) y [matriz para revisión humana](catalogo/matriz_revision_humana_perfil_basico.csv). No se registra una aceptación de Ariel o Jerson sin su decisión.

---

# Anexo: matriz histórica de Ariel

La siguiente matriz registra la revisión de Ariel sobre el commit `ce39d20`. Sus hallazgos y resultados se conservan íntegros como evidencia histórica; para el estado del código posterior, consulte la matriz principal anterior y el seguimiento del PR 60. Algunas observaciones ya cambiaron después de la revisión y no deben interpretarse como resultados de una nueva prueba.

# Matriz de trazabilidad — ISO-Guía 29110

| Campo | Registro |
|---|---|
| Responsable | Ariel Llumiquinga (LT/AN) |
| Fecha | 13 de diciembre de 2026 |
| Actividad ISO/IEC 29110 | IS.3 (arquitectura y diseño trazados a requisitos), con resultados de IS.4 e IS.5 |
| Requisitos | [`docs/requisitos.md`](requisitos.md), línea base validada por el CL en la PR #19 |
| Diseño | [`docs/diseno_software.md`](diseno_software.md) |
| Código trazado | PR #60, rama `feat/listas-evidencias-admin`, commit `ce39d20`. Es la versión más completa y la que repara `main`; si se integra con cambios, actualizar las rutas y los estados |
| Evidencias de prueba | Pruebas automáticas de `ce39d20` (servidor 28/28, app 34/34, análisis sin problemas), [prueba de instalación y funcional](evidencias/IS/prueba_instalacion_ariel.md) (PR #61, casos F1–F12) y [revisión de seguridad y accesibilidad](evidencias/IS/revision_seguridad_accesibilidad.md) (PR #62, hallazgos S1–S5 y A1–A4) |

## Cómo leer la matriz

Cada fila sigue un requisito hasta su evidencia: **requisito → diseño → código → prueba automática → prueba manual → estado**.

| Estado | Significado |
|---|---|
| **Verificado** | Todos los criterios de aceptación tienen una prueba con resultado correcto |
| **Parcial** | Algunos criterios están verificados; los demás se nombran en «Pendiente o desviación» |
| **No cumple** | Una prueba mostró que un criterio no se cumple |
| **Sin prueba** | Hay implementación, pero ningún criterio se ha probado todavía |

Abreviaturas de rutas: `S/` = `server/lib/`, `A/` = `app/lib/`, `ST/` = `server/test/`, `AT/` = `app/test/`. F1–F12 son los casos del registro de instalación. §n remite a la sección del diseño.

## 1. Requisitos funcionales

| Req. | Módulo | Diseño | Código | Prueba automática | Prueba manual | Estado | Pendiente o desviación |
|---|---|---|---|---|---|---|---|
| RF-01 Listar partes agrupadas | M1 | §3.1 | `A/catalog/catalog_page.dart`, `A/catalog/catalog.dart`, `app/assets/catalog.json` | `AT/catalog_data_test.dart` (14 partes), `AT/catalog_page_test.dart` (agrupadas, filtro) | F1 | Verificado | La biblioteca es pública: desviación de DP-01 (S5) |
| RF-02 Ficha con introducción y fuentes | M2 | §3.1 | `A/catalog/catalog_part_page.dart`, `app/assets/parts/*.json`, `app/tool/build_catalog_parts.ps1`, `docs/catalogo/29110-*.md` | `AT/catalog_part_details_test.dart` (campos, aviso pendiente, fuente HTTPS) | Revisión de fichas en `docs/evidencias/IS/revision_fichas_catalogo.md` | Parcial | 4 fichas pendientes de revisión (1-1, 1-2, 2-1, 3-2) |
| RF-03 Mapa de la familia | M1 | §3.1 | `A/catalog/family_map_page.dart` | `AT/family_map_test.dart` (agrupa, abre ficha, 14 enlaces) | — | Parcial | Falta el recorrido manual del mapa en el navegador |
| RF-16 Búsqueda por palabra clave | M1 | §3.1 | `A/catalog/catalog.dart`, `A/catalog/catalog_page.dart` | `AT/catalog_page_test.dart` (código, sin tildes, sin resultados), `AT/catalog_data_test.dart` | — | Parcial | Falta la prueba manual |
| RF-04 Botón de consulta de la norma | M3 | §3.1 | `A/catalog/catalog_part_page.dart`, `S/official_sources.dart` | `AT/catalog_part_details_test.dart` (abre la fuente; una ficha pendiente no ofrece enlace) | — | Parcial | Jerson debe probar los 14 enlaces (RD-03) |
| RF-05 Registrar organizaciones | M4 | §3.2, §4 | `S/evaluation_store.dart`, `S/evaluation_api.dart`, `A/evaluation/evaluation_home_page.dart` | `ST/evaluation_store_test.dart` (más de 25 con advertencia, reapertura), `AT/evaluation_home_test.dart` | F4 | Verificado | — |
| RF-06 Lista de verificación por parte | M4 | §3.2, §4 | `S/initial_checklists.dart`, `S/initial_checklists_data.dart`, `S/*_original.dart`, `A/evaluation/evaluation_checklist_page.dart` | `ST/initial_checklists_test.dart`, `ST/evaluation_api_test.dart` | F4 | **No cumple** | Las evaluaciones nuevas solo pueden usar las listas preliminares; las revisadas por el equipo quedan fuera (revisión de la PR #60, punto 1) |
| RF-07 Cuatro valores de respuesta | M4 | §3.2 | `S/answer_value.dart`, `S/answer_store.dart`, `S/answer_api.dart` | `ST/answer_store_test.dart` (C, P, NC, NA y respuesta vigente), `AT/evaluation_from_catalog_test.dart` | F5 | Verificado | — |
| RF-08 Evidencias, observación, responsable y fecha | M4 | §3.2, §4 | `S/answer_api.dart` (adjuntos), `S/answer_store.dart` (`answer_attachments`) | `ST/answer_store_test.dart` (enlaces HTTP(S)), `ST/answer_api_test.dart`, `AT/attachment_client_test.dart` | F5, F6 | Parcial | Límite de 5 MB en lugar de 10 MB (CA-08.2); sin descripción por evidencia (CA-08.3); no se pueden eliminar (CA-08.4); un solo enlace por respuesta |
| RF-09 Porcentaje de cumplimiento | M5 | §3.3 | `S/score.dart`, `S/score_service.dart`, `S/score_api.dart` | `ST/score_test.dart` (fórmula, pendientes en T, NA), `ST/score_service_test.dart` | F7, F8 | Verificado | — |
| RF-10 Estado de aplicación | M5 | §3.3 | `S/score.dart`, `S/score_persistence.dart` | `ST/score_test.dart` (valor exacto, evidencia para Conforme) | F8 (umbrales 40, 80 y 100) | Verificado | — |
| RF-11 Tablero con indicadores y gráficos | M5 | §3.3 | `A/dashboard/dashboard_page.dart`, `S/score_service.dart` | `AT/dashboard_page_test.dart`, `ST/score_service_test.dart` | F10 | Parcial | La organización recibe un estado (contra RN-08); no se listan las 14 partes (CA-11.1); falta el gráfico por norma (CA-11.2) y el detalle por proceso en el tablero (CA-11.3) |
| RF-12 Brechas con acción de mejora | M5 | §3.3 | `A/dashboard/dashboard_page.dart`, `S/score_service.dart` (`gapDetails`), columna `improvement_action` | `AT/dashboard_page_test.dart`, `ST/integration_workflow_test.dart` | F5, F10 | Parcial | Sin filtros de brechas (CA-12.4); el texto «Pendiente de definir» no coincide con «Sin acción definida» (CA-12.3) |
| RF-14 Historial y comparación del avance | M4, M5 | §3.2 | `S/answer_store.dart` (`answer_history`), `S/evaluation_api.dart` (`/finalize`) | `ST/answer_store_test.dart`, `ST/answer_api_test.dart`, `ST/evaluation_store_test.dart` | F5 (eventos de historial), F9 | Verificado | Mejora propuesta por Jerson: mostrar el porcentaje en cada fila de «Evaluaciones guardadas» |
| RF-13 Reportes en PDF u hoja de cálculo | M6 | §3.4 | `S/report_api.dart` | `ST/report_api_test.dart`, `ST/integration_workflow_test.dart` | F11 | **No cumple** | Solo CSV, no PDF ni XLSX (CA-13.1). En Excel con configuración es-EC cada fila queda en una columna. Estado en inglés y porcentaje sin redondear; sin fecha y usuario de generación (CA-13.3); sin reporte de organización (CA-13.4); nombre de archivo incompleto (CA-13.6) |
| RF-15 Administración y control por rol | M7 | §3.5, §5 | `S/user_api.dart`, `S/auth_store.dart`, `S/catalog_admin_api.dart`, `S/request_security.dart`, `A/admin/*.dart` | `ST/user_api_test.dart`, `ST/auth_store_test.dart`, `ST/catalog_admin_api_test.dart`, `AT/user_admin_test.dart`, `AT/catalog_admin_test.dart` | F3 | Parcial | La administración de contenido solo crea versiones preliminares, sin aprobar una versión. Falta la prueba manual de crear un ítem en M7 y evaluarlo (CA-RNF06.2) |

## 2. Requisitos no funcionales

| Req. | Diseño | Implementación o medio | Prueba o evidencia | Estado | Pendiente o desviación |
|---|---|---|---|---|---|
| RNF-01 Marcar un ítem en menos de tres clics | §3.2 | Botones C/P/NC/NA visibles en cada pregunta | `AT/evaluation_from_catalog_test.dart` (de la ficha a NA en dos clics); F5 (un clic por respuesta) | Parcial | CA-RNF01.1–01.2 exigen dos personas que no hayan usado el sistema, con registro de clics |
| RNF-02 Persistencia | §4, §6 | SQLite en el servidor; sesiones en la base | `ST/evaluation_store_test.dart` (reabre en otra conexión); F12 (reinicio) | Parcial | CA-RNF02.2: acceso desde otro equipo, pendiente de despliegue; CA-RNF02.3: cambio de M7 tras reinicio, sin probar |
| RNF-03 Seguridad | §1, §5 | Argon2id, cookie `HttpOnly`/`SameSite=Strict`, CSRF, permisos en el servidor | `ST/auth_store_test.dart`, `ST/session_api_test.dart`, `ST/user_api_test.dart`; PR #62 (CA-RNF03.1–03.7) | Verificado | Hallazgos S1 (tiempo de respuesta revela usuarios) y S2 (sin límite de intentos) antes de exponer a la red; S5 (DP-01) |
| RNF-04 Ficha y lista en menos de 2 s | §6 | App compilada servida por el mismo servicio | Tiempos del servidor medidos el 13 dic.: ficha de 5-1-2 (JSON) en 5 ms, `main.dart.js` (2,8 MB) en 21 ms, en el mismo equipo | Sin prueba | CA-RNF04.1–04.3 piden cinco aperturas en el navegador de la ficha y de la lista de 5-1-2, con equipo, navegador y versión |
| RNF-05 Mantenibilidad | §2 | Capas separadas (`app/`, `server/lib/`, SQLite); README por paquete | `dart analyze` y `flutter analyze` sin problemas; 28 + 34 pruebas pasan en `ce39d20` | Parcial | CA-RNF05.3 (comentarios de responsabilidad en cada módulo), sin revisar; la versión entregada aún no está identificada (#60 sin integrar) |
| RNF-06 Portabilidad | §6 | Instalación local según `server/README.md` y Docker Compose (`docs/DOCKER_COMPOSE.md`) | PR #61: instalación reproducida en un segundo equipo, con incidencia del puerto ocupado | Parcial | CA-RNF06.1 pide seguir el **manual técnico** (se siguió el README); CA-RNF06.2 (crear ítem en M7 y evaluarlo) pendiente; Docker sin probar |
| RNF-07 Accesibilidad | §6 | Tema de colores, `tooltip` en íconos, etiquetas con texto | PR #62 (CA-RNF07.1–07.4) | **No cumple** | A1 contraste; A2 semántica desactivada; A3 idioma `en-US`; A4 recorrido con teclado pendiente |

## 3. Reglas, decisiones del cliente y datos

| Elemento | Código | Prueba | Estado |
|---|---|---|---|
| DP-01 Todo el sistema exige sesión | `S/server_app.dart` (la #60 quitó la protección de la biblioteca) | F1 | **Desviación**: decisión pendiente del equipo y del CL |
| DP-02 Todo NA → «—» | `S/score.dart` | `ST/score_test.dart`; F8 | Verificado |
| DP-03 0 % con NC → En inicio | `S/score.dart` | `ST/score_test.dart`; F8 | Verificado |
| DP-04 Pendientes cuentan en T | `S/score.dart` | `ST/score_test.dart`; F7 | Verificado |
| DP-05 Conforme exige evidencia | `S/score.dart` | `ST/score_test.dart`; F8 (archivo y enlace cuentan) | Verificado |
| DP-06 Estado con valor exacto | `S/score.dart` | `ST/score_test.dart`; F8 | Verificado |
| DP-07 Consultor en solo lectura | `S/request_security.dart`, APIs | `AT/evaluation_home_test.dart`; F3 | Verificado |
| DP-08 Evaluación finalizada inmutable | `S/answer_store.dart`, `S/evaluation_api.dart` | `ST/answer_store_test.dart`; F9 | Verificado |
| DP-09 / RN-08 Promedio simple de la organización | `S/score_service.dart` | `ST/score_service_test.dart`; F10 | Parcial: el cálculo coincide, pero el tablero asigna un estado a la organización |
| RN-07 Resultado por proceso | `S/score.dart` | `ST/score_test.dart`; F7 | Parcial: ítems con proceso «Tema: …» aparecen como procesos (revisión de la PR #60, punto 6) |
| RD-01 Las 14 partes | `app/assets/catalog.json` | `AT/catalog_data_test.dart` | Verificado |
| RD-02 Campos de cada ficha | `app/tool/build_catalog_parts.ps1`, `app/assets/parts/` | `AT/catalog_part_details_test.dart` | Parcial: 4 fichas con campos vacíos o pendientes |
| RD-03 Origen y calidad | `docs/catalogo/fuentes.md` | Matriz de fuentes (PR #30) y verificación de fuentes y ediciones (PR #29) | Parcial: falta la prueba de los 14 enlaces |
| RD-04 Lista de cada parte (≥ 5 ítems) | `S/initial_checklists*.dart` | `ST/initial_checklists_test.dart` | Parcial: listas vigentes preliminares (RF-06) |
| RD-05 Lista del Perfil Básico | `S/*_original.dart` (47 preguntas), `docs/catalogo/trazabilidad_tabla7.md` | Relación con la Tabla 7 de la guía | Parcial: contraste manual contra 29110-5-1-2 pendiente (Ariel, sin IA) |
| RD-06 Atributos de apartados e ítems | `checklist_items` en `S/evaluation_store.dart` | `ST/catalog_admin_api_test.dart` | Verificado |
| RD-07 Modelo de datos | 9 tablas SQLite (`users`, `auth_sessions`, `organizations`, `checklist_versions`, `checklist_items`, `evaluations`, `answers`, `answer_history`, `answer_attachments`) | `ST/evaluation_store_test.dart` (migración) | Verificado |
| RD-08 Extensibilidad | `S/catalog_admin_api.dart` (versiones nuevas sin recompilar) | `ST/catalog_admin_api_test.dart`, `AT/catalog_admin_test.dart` | Parcial: las versiones nuevas no pueden aprobarse |
| RD-09 Datos de ejemplo | — | — | Sin prueba: falta la organización de ejemplo con su reporte (entregable 6) |

## 4. Resumen de cobertura

| Grupo | Total | Verificado | Parcial | No cumple | Sin prueba |
|---|---|---|---|---|---|
| RF | 16 | 6 | 8 | 2 | 0 |
| RNF | 7 | 1 | 4 | 1 | 1 |

Todos los requisitos tienen estado explícito. Lo que impide cerrar la matriz:

1. **Desviaciones que corrige el código** (Alexander): RF-06 (listas preliminares), RF-13 (reporte), RNF-07 (A1–A3), el estado de la organización en RF-11 y las brechas de RF-08, RF-11 y RF-12.
2. **Decisión** (Jerson como CL, con el equipo): DP-01.
3. **Pruebas manuales pendientes:**
   - RNF-01: dos personas nuevas;
   - RNF-04: tiempos en el navegador;
   - RNF-06.2: crear un ítem en M7 y evaluarlo;
   - RNF-07: recorrido con teclado;
   - RF-03 y RF-16: recorrido manual;
   - RF-04: los 14 enlaces.
4. **Contenido:** las 4 fichas pendientes, el contraste de las 47 preguntas del Perfil Básico y el reporte de una organización de ejemplo.

Al integrarse la PR #60, o cuando se corrija cualquiera de estos puntos, se actualizan la fila y el resumen en el mismo PR que hace el cambio.

# Plan del proyecto — ISO-Guía 29110

| Campo | Registro |
|---|---|
| Responsable | Leidy Saraguro (GP/ET) |
| Estado | Propuesta de planificación para revisión del equipo |
| Inicio académico | 26 de noviembre de 2026, explicación en clase |
| Inicio técnico | 29 de noviembre de 2026, commit inicial [`a446713`](https://github.com/alexnacato/ISO_29110_GUIA/commit/a446713) |
| Entrega | 10 de diciembre de 2026, de 11:00 a 13:00, hora de Ecuador continental |
| Alcance | [Enunciado del trabajo](enunciado.md), [roadmap](ROADMAP.md) y [guía operativa](GUIA_OPERATIVA_EQUIPO.md) |

## Equipo y recursos

La composición de cuatro integrantes fue confirmada por Leidy. La jornada de estudio es de 07:00 a 13:00. Para planificar se reservan bloques vespertinos de 14:00 a 18:00 del 7 al 9 de diciembre, hasta 12 horas por persona en ese tramo. La ventana de entrega del día 10 se gestiona por separado. Las horas por tarea son estimaciones de esfuerzo restante, no mediciones de jornadas anteriores.

| Persona | Rol | Trabajo y revisión |
|---|---|---|
| Leidy Saraguro | GP/ET | Enunciado, plan, cuatro fichas, seguimiento y cierre. Jerson revisa alcance y Ariel contenido normativo. |
| Alexander Ñacato | DIS/PR | Diseño, integración de fichas, aplicación, instalación y manual técnico. Ariel revisa y Jerson prueba los flujos. |
| Ariel Llumiquinga | LT/AN | Requisitos, trazabilidad, seis fichas y revisión normativa. Jerson valida requisitos y Alexander verifica viabilidad. |
| Jerson Llumiquinga | CL/ET | Cuatro fichas, validación, casos, manual de usuario y aceptación. Ariel revisa contenido y Alexander atiende defectos. |

Recursos previstos: repositorio GitHub, tablero Kanban, entorno Flutter/Dart y SQLite, catálogo oficial ISO, acceso bibliotecario autorizado cuando corresponda y un segundo equipo para probar instalación. La evidencia de trabajo se guarda en `docs/`. Las credenciales de prueba se facilitan por canal privado.

## Punto de partida comprobable

| Fecha | Hecho registrado | Evidencia |
|---|---|---|
| 26 nov. | Explicación académica del proyecto, reportada por Leidy. | Información de la responsable de GP. |
| 29 nov. | Inicialización del repositorio e integración del esqueleto Flutter. | [PR #1](https://github.com/alexnacato/ISO_29110_GUIA/pull/1) |
| 30 nov. | Roadmap, guía y tablero de arranque publicados. | [PR #3](https://github.com/alexnacato/ISO_29110_GUIA/pull/3) |
| 5 dic. | Cuatro fichas de Jerson y catálogo inicial integrados. | [PR #4](https://github.com/alexnacato/ISO_29110_GUIA/pull/4) y [PR #5](https://github.com/alexnacato/ISO_29110_GUIA/pull/5) |
| 6 dic. | Jerson registró la validación funcional. Ariel registró las fuentes. | [Validación](https://github.com/alexnacato/ISO_29110_GUIA/blob/c64e803/docs/evidencias/IS/validacion_requisitos.md) y [matriz de fuentes](https://github.com/alexnacato/ISO_29110_GUIA/blob/027ffb4/docs/catalogo/fuentes.md) |

El cronograma D1–D14 del roadmap orienta el orden. Dado el plazo del 10 de diciembre, este plan usa fechas de calendario, reconoce el avance previo y concentra los bloques restantes en revisión, integración y entrega.

## Cronograma restante

| Fecha | GP — Leidy | LT/AN — Ariel | DIS/PR — Alexander | CL/ET — Jerson | Salida comprobable |
|---|---|---|---|---|---|
| 7 dic., 14:00–18:00 | Enunciado y plan (1 h); cuatro fichas, fuentes y listas (3 h). | Revisar línea base y priorizar fichas y fuentes (4 h). | Revisar ramas, versión candidata y datos que se pueden integrar (4 h). | Revisar alcance y preparar casos de catálogo, evaluación y permisos (4 h). | PR de planificación y contenido revisable, casos con esperado y versión objetivo. |
| 8 dic., 14:00–18:00 | Atender revisión de fichas (2 h); registrar estado del plan y estructurar informe y evidencias (2 h). | Revisar fichas e ítems e identificar bloqueos de edición o acceso (4 h). | Integrar contenido revisado y probar persistencia, cálculo y exportación según disponibilidad (4 h). | Ejecutar casos sobre la versión disponible y avanzar manual de usuario (4 h). | Versión identificada, incidencias y resultados vinculados al PR o requisito. |
| 9 dic., 14:00–18:00 | Integrar informe e índice (2 h); comprobar entregables y ensayar demo (2 h). | Revisar trazabilidad, fuentes e instalación (4 h). | Corregir defectos críticos, cerrar instalación y manual técnico (4 h). | Repetir pruebas críticas, revisar el reporte de ejemplo y ensayar la demo (4 h). | Candidata con pruebas, manuales, reporte y lista de brechas explícita. |
| 10 dic., 11:00–13:00 | Verificar paquete, coordinar demo y registrar entrega (hasta 2 h). | Apoyar comprobación técnica y defensa. | Operar la versión identificada en la demo. | Registrar decisión de aceptación después de la demostración. | Siete entregables cotejados o faltantes comunicados con su impacto; registro real de entrega. |

Cuando documentación y código puedan avanzar en paralelo, el equipo prioriza M1–M5 por la condición de aprobación de la guía ESPE. M6 y M7 siguen en alcance. Su cierre depende de evidencia del sistema, incluidos el reporte exportado y las pruebas de permisos. El plan no presupone su disponibilidad en una rama determinada.

## Riesgos y dependencias

| Riesgo | Responsable | Acción y condición de cierre |
|---|---|---|
| Plazo reducido o ramas pendientes de integrar | Leidy y Alexander | Identificar candidata y asignar primero defectos que impidan demostrar M1–M5. Vincular cada entrega a un commit. |
| Texto completo de 2-1 y 3-2 de pago | Leidy y Ariel | Gestionar acceso autorizado o consultar al docente sobre el alcance aceptable. Mantener la fuente oficial y el estado separado de ficha y lista. |
| Contenido sin revisar o discrepancia de ediciones | Ariel | Revisar fuentes, IDs y cobertura antes de la integración. Dejar decisión trazable para las ediciones que difieran de la guía. |
| Instalación o permisos fallan en la demo | Alexander y Jerson | Reproducir la instalación con Ariel y ejecutar casos por rol en la candidata. Registrar defectos y repetir al corregir. |
| Sobrescritura del Kanban compartido | Leidy | Coordinar una edición del `.xlsm` a la vez. Registrar los vínculos de PR y evidencias en las notas. |
| Permiso de publicación de Leidy sin comprobar | Leidy y Alexander | Verificar invitación y permiso de escritura antes de publicar las ramas. |

## Seguimiento, cambios y entrega

- **GP.1.** Jerson revisa el alcance y el equipo revisa disponibilidad, riesgos y calendario mediante el PR de planificación. El registro IS.1 identifica quién revisó el plan y cuándo.
- **GP.2.** Al cierre de cada bloque registrar en `docs/evidencias/GP/seguimiento.md` el resultado esperado y observado, horas reales si están disponibles, bloqueo, responsable y enlace. Alexander y Leidy coordinan un respaldo identificado por versión. Se registra método, fecha y verificación después de ejecutarlo.
- **GP.3.** Ante un cambio registrar fecha, motivo, impacto y acción. Jerson decide los cambios de alcance, y Leidy vincula la decisión a la versión afectada y al seguimiento.
- **GP.4.** Identificar commit de entrega, cotejar los siete artefactos y registrar la decisión real de Jerson posterior a la demostración.

## Control de versiones

Usar ramas desde `main` actualizado. `docs/project-plan` cubre GP.1 y TK-002; `docs/catalog-foundations`, las cuatro partes; `docs/progress-control`, el seguimiento y los cambios; `docs/final-delivery`, el informe y el paquete. Cada PR documenta propósito, criterio, comprobación, límites y revisor. Los autores conservan sus commits mediante **Merge pull request**. Los registros de prueba indican alcance, versión, resultado esperado y observado.

El informe técnico debe documentar el uso real de IA. Como insumo para esa declaración, se empleó asistencia para consultar fuentes públicas, estructurar borradores, proponer estimaciones y comprobar la coherencia de documentos.

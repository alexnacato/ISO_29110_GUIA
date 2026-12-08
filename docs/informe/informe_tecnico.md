# Informe técnico — ISO-Guía 29110

**Asignatura:** Aseguramiento de la Calidad del Software, ESPE
**Equipo:** Alexander Ñacato, Leidy Saraguro, Jerson Llumiquinga y Ariel Llumiquinga
**Estado:** versión de integración para revisión. La configuración entregable se identifica al cierre.

## Introducción y alcance

ISO-Guía 29110 reúne una biblioteca digital de la familia ISO/IEC 29110 y un flujo de autoevaluación orientado a entidades muy pequeñas. El proyecto cubre las 14 partes de la Tabla 6 de la guía ESPE, con fichas, fuentes y listas. El sistema registra evaluaciones y presenta sus resultados. El equipo aplica el Perfil Básico a la gestión y construcción del propio proyecto y reúne los productos GP e IS como evidencia.

## Requisitos

La [especificación v1.0](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/requisitos.md) describe catálogo, consulta de fuentes, evaluación con evidencias, tablero, exportación y administración por roles. La [validación del cliente interno](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/evidencias/IS/validacion_requisitos.md) registra la aceptación de las decisiones DP-01 a DP-09. El cumplimiento se calcula como `(C + 0,5 × P) / (T − NA) × 100`. Los ítems sin responder cuentan en el total y los NA se excluyen. Los estados académicos se aplican según el resultado exacto y la evidencia, siguiendo la especificación.

## Arquitectura y modelo de datos

La [propuesta de diseño integrada](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/diseno_software.md) separa la interfaz Flutter Web, el servicio HTTP Dart y la persistencia SQLite. Flutter ofrece una interfaz web y el servicio concentra permisos y reglas de cálculo. SQLite conserva la información en una base local al servidor, con transacciones para operaciones relacionadas. Esta descripción debe cotejarse con el despliegue utilizado en la entrega.

Una organización tiene evaluaciones, y cada evaluación utiliza una versión de lista. La evaluación vincula la organización, la lista y los usuarios responsables. Las respuestas corresponden a ítems y pueden asociarse con evidencias descritas. La candidata contempla enlaces y archivos adjuntos por respuesta en los incrementos M4 de las PR #40–#43, aún en revisión e integración. El historial permite rastrear cambios. El catálogo identifica las 14 partes y sus fuentes; la PR #55 ya integró sus fichas en `main`. Las listas agrupan los ítems por apartado. La visualización del modelo y la trazabilidad final deben corresponder al esquema de la candidata.

## Verificación y resultados

La base documentada en el [PR #28](https://github.com/alexnacato/ISO_29110_GUIA/pull/28) incluye implementación de persistencia y finalización de evaluaciones en el servicio. Para cerrar esta sección se requieren resultados ejecutados sobre la versión entregada. Los resultados se registran con fecha, entorno, commit, requisito, esperado, observado y enlace a evidencia.

| Comprobación | Referencia para la evidencia | Responsable de aportar |
|---|---|---|
| Navegación, fichas y acceso a las 14 fuentes | Casos RF-01 a RF-04 y RF-16 | Jerson y Ariel |
| Registro, guardado, reapertura y evidencias | Casos RF-05 a RF-08 y RF-14 | Jerson y Alexander |
| Cálculo, casos límite y brechas | Casos RF-09 a RF-12 y reglas RN | Jerson, Ariel y Alexander |
| Exportación, permisos e instalación | Casos RF-13, RF-15, RNF-03 y RNF-06 | Alexander, Ariel y Jerson |

La demostración y aceptación se registran en el cierre GP.4 cuando se disponga de la candidata y el resultado del cliente.

## Declaración de uso de IA

Leidy Saraguro aportó los datos académicos y las condiciones de planificación. Se utilizó IA generativa como apoyo para organizar los documentos, consultar fuentes públicas y preparar borradores del plan y las fichas. La declaración se consolida con el uso real de IA del resto del equipo antes de exportar el informe.

## Referencias

- Guía de actividad del proyecto final, parcial 2. (2026). *Desarrollo del sistema ISO-Guía 29110*. Universidad de las Fuerzas Armadas ESPE.
- ISO/IEC. (2024a). *Systems and software engineering — Lifecycle profiles for very small entities (VSEs) — Part 1-1: Overview* (ISO/IEC 29110-1-1:2024). International Organization for Standardization. https://www.iso.org/standard/85337.html
- ISO/IEC. (2025c). *Systems and software engineering — Life cycle profiles for very small entities (VSEs) — Part 5-1-2: Software engineering guidelines for the generic Basic profile* (ISO/IEC 29110-5-1-2:2025). International Organization for Standardization. https://www.iso.org/standard/82669.html

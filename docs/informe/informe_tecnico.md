# Informe técnico — ISO-Guía 29110

**Asignatura:** Aseguramiento de la Calidad del Software, ESPE
**Equipo:** Alexander Ñacato, Leidy Saraguro, Jerson Llumiquinga y Ariel Llumiquinga
**Estado:** versión de integración para revisión. La configuración entregable se identifica al cierre.

## Introducción y alcance

ISO-Guía 29110 reúne una biblioteca digital de la familia ISO/IEC 29110 y un flujo de autoevaluación orientado a entidades muy pequeñas. La visión general de la serie orienta la selección de perfiles y documentos (ISO/IEC, 2024a). El proyecto cubre las 14 partes de la Tabla 6 de la guía ESPE, con fichas, fuentes y listas. El sistema registra evaluaciones y presenta sus resultados. El equipo aplica el Perfil Básico (ISO/IEC, 2025c) a la gestión y construcción del propio proyecto y reúne los productos GP e IS como evidencia.

## Requisitos

La [especificación v1.0](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/requisitos.md) describe catálogo, consulta de fuentes, evaluación con evidencias, tablero, exportación y administración por roles. La [validación del cliente interno](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/evidencias/IS/validacion_requisitos.md) registra la aceptación de las decisiones DP-01 a DP-09. El cumplimiento se calcula como `(C + 0,5 × P) / (T − NA) × 100`. Los ítems sin responder cuentan en el total y los NA se excluyen. Los estados académicos se aplican según el resultado exacto y la evidencia, siguiendo la especificación.

## Arquitectura y modelo de datos

La [propuesta de diseño integrada](https://github.com/alexnacato/ISO_29110_GUIA/blob/main/docs/diseno_software.md) separa la interfaz Flutter Web, el servicio HTTP Dart y la persistencia SQLite. Flutter ofrece una interfaz web y el servicio concentra permisos y reglas de cálculo. SQLite conserva la información en una base local al servidor, con transacciones para operaciones relacionadas. Esta descripción debe cotejarse con el despliegue utilizado en la entrega.

Una organización tiene evaluaciones, y cada evaluación utiliza una versión de lista. La evaluación vincula la organización, la lista y los usuarios responsables. Las respuestas corresponden a ítems y pueden asociarse con evidencias descritas. La candidata contempla enlaces y archivos adjuntos por respuesta en los incrementos M4 de las PR #40–#43, aún en revisión e integración. El historial permite rastrear cambios. El catálogo identifica las 14 partes y sus fuentes; la PR #55 ya integró sus fichas en `main`. Las listas agrupan los ítems por apartado. La visualización del modelo y la trazabilidad final deben corresponder al esquema de la candidata.

## Verificación y resultados

El [índice de Flutter del corte `56aa30b`](https://github.com/alexnacato/ISO_29110_GUIA/blob/56aa30b/app/assets/parts/index.json) enumera 14 fichas versionadas. Falta registrar las pruebas de navegación, enlaces y listas sobre la candidata.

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
- ISO/IEC. (2011). *Software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-1-2: Management and engineering guide: Generic profile group: Basic profile* (ISO/IEC TR 29110-5-1-2:2011; retirada). International Organization for Standardization. https://www.iso.org/standard/51153.html
- ISO/IEC. (2012). *Software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-1-1: Management and engineering guide: Generic profile group: Entry profile* (ISO/IEC TR 29110-5-1-1:2012; retirada). International Organization for Standardization. https://www.iso.org/standard/60389.html
- ISO/IEC. (2014). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-6-2: Systems engineering — Management and engineering guide: Generic profile group: Basic profile* (ISO/IEC TR 29110-5-6-2:2014). International Organization for Standardization. https://www.iso.org/standard/63371.html
- ISO/IEC. (2015a). *Software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 2-1: Framework and taxonomy* (ISO/IEC 29110-2-1:2015). International Organization for Standardization. https://www.iso.org/standard/62712.html
- ISO/IEC. (2015b). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-6-1: Systems engineering — Management and engineering guide: Generic profile group: Entry profile* (ISO/IEC TR 29110-5-6-1:2015). International Organization for Standardization. https://www.iso.org/standard/66342.html
- ISO/IEC. (2017). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-1-3: Software engineering — Management and engineering guide: Generic profile group — Intermediate profile* (ISO/IEC TR 29110-5-1-3:2017). International Organization for Standardization. https://www.iso.org/standard/69603.html
- ISO/IEC. (2018a). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 3-2: Conformity certification scheme* (ISO/IEC 29110-3-2:2018). International Organization for Standardization. https://www.iso.org/standard/62732.html
- ISO/IEC. (2018b). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 4-1: Software engineering — Profile specifications: Generic profile group* (ISO/IEC 29110-4-1:2018). International Organization for Standardization. https://www.iso.org/standard/67223.html
- ISO/IEC. (2018c). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-1-4: Software engineering: Management and engineering guidelines: Generic profile group: Advanced profile* (ISO/IEC TR 29110-5-1-4:2018). International Organization for Standardization. https://www.iso.org/standard/72898.html
- ISO/IEC. (2018d). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 5-3: Service delivery guidelines* (ISO/IEC TR 29110-5-3:2018). International Organization for Standardization. https://www.iso.org/standard/69049.html
- ISO/IEC. (2020). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 3-1: Process assessment guidelines* (ISO/IEC TR 29110-3-1:2020). International Organization for Standardization. https://www.iso.org/standard/71951.html
- ISO/IEC. (2022). *Software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 2-1: Framework and taxonomy — Amendment 1: Update of references and editorial improvements* (ISO/IEC 29110-2-1:2015/Amd 1:2022). International Organization for Standardization. https://www.iso.org/standard/82492.html
- ISO/IEC. (2024a). *Systems and software engineering — Lifecycle profiles for very small entities (VSEs) — Part 1-1: Overview* (ISO/IEC 29110-1-1:2024). International Organization for Standardization. https://www.iso.org/standard/85337.html
- ISO/IEC. (2024b). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 1-2: Vocabulary* (ISO/IEC 29110-1-2:2024). International Organization for Standardization. https://www.iso.org/standard/85338.html
- ISO/IEC. (2025a). *Systems and software engineering — Lifecycle profiles for Very Small Entities (VSEs) — Part 3-2: Conformity certification scheme — Amendment 1: Removal of requirement for 3-year recertification* (ISO/IEC 29110-3-2:2018/Amd 1:2025). International Organization for Standardization. https://www.iso.org/standard/91116.html
- ISO/IEC. (2025b). *Systems and software engineering — Life cycle profiles for very small entities (VSEs) — Part 5-1-1: Software engineering guidelines for the generic Entry profile* (ISO/IEC 29110-5-1-1:2025). International Organization for Standardization. https://www.iso.org/standard/85420.html
- ISO/IEC. (2025c). *Systems and software engineering — Life cycle profiles for very small entities (VSEs) — Part 5-1-2: Software engineering guidelines for the generic Basic profile* (ISO/IEC 29110-5-1-2:2025). International Organization for Standardization. https://www.iso.org/standard/82669.html
- ISO/IEC. (2025d). *Systems and software engineering — Life cycle profiles for very small entities (VSEs) — Part 5-4: Agile software development guidelines* (ISO/IEC 29110-5-4:2025). International Organization for Standardization. https://www.iso.org/standard/82668.html

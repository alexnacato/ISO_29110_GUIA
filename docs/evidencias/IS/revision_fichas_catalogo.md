# Registro de revisión de fichas y listas del catálogo

> **Producto de trabajo ISO/IEC 29110:** Resultados de verificación del contenido del catálogo (fichas M1–M3 y listas M4), antes de su integración en la aplicación.
> **Tarea del proyecto:** R05 (`docs/catalog-review`). **Criterios:** `docs/requisitos.md` v1.0 (RD-01 a RD-06, RES-04, RES-05) y la plantilla `docs/catalogo/PLANTILLA_PARTE_29110.md`.

## 1. Control del registro

| Campo | Valor |
|---|---|
| Revisor (LT/AN) | Ariel Llumiquinga |
| Fecha de la revisión | 2026-12-06 |
| Versión revisada | `main` en el commit `e4d2989` (PR #4) |
| Archivos revisados | `29110-3-1.md`, `29110-5-3.md`, `29110-5-6-1.md`, `29110-5-6-2.md` (autor: Jerson Llumiquinga) |
| Pendientes de recibir | `29110-1-1`, `29110-1-2`, `29110-2-1`, `29110-3-2` (Leidy); `29110-4-1`, `29110-5-1-1`, `29110-5-1-2`, `29110-5-1-3`, `29110-5-1-4`, `29110-5-4` (Ariel) |

## 2. Procedimiento

1. Se abrió la página oficial de cada parte en iso.org y se comprobaron código, título, edición, estado, precio (tipo de acceso) y avisos de reemplazo.
2. Se comprobó que la URL del botón (M3) sea la ficha oficial de ISO con HTTPS y que no se suba ningún documento de pago al repositorio (RES-04).
3. Se revisó que la introducción, el propósito, la audiencia y la relación con otras partes estén redactados con palabras propias y citen la fuente (RES-05, RD-03).
4. Se revisaron las listas: número de ítems (RD-04: mínimo 5), IDs únicos (RD-06), celdas completas, evidencia esperada, rol y fuente de cada ítem, y coherencia con el contenido declarado en la ficha.
5. Se contrastó cada ficha con los requisitos que la usan (sección 3.1).

**Límite de la revisión:** la paráfrasis se revisó por su redacción y sus citas. No se comparó palabra por palabra con el texto de ISO, que no se descargó para esta revisión.

### 3.1 Coherencia con `docs/requisitos.md`

| Requisito | Qué se comprobó | Resultado |
|---|---|---|
| RD-01 | Código, edición y tipo de documento de las 14 partes de la Tabla 6 | ✅ Las cuatro coinciden |
| RD-02 | Campos de la ficha: código, título, edición, tipo, propósito, introducción, audiencia, perfiles, contenido, normas vinculadas, enlace, tipo de acceso, fuentes, fecha de consulta y base de la información | ✅ Presentes. Propósito y audiencia, y perfiles y relaciones, comparten apartado; se separan al generar el JSON |
| RF-04 / CA-04.4 | El enlace corresponde al tipo de acceso: ficha oficial de ISO, y las gratuitas se obtienen sin costo en esa misma página | ✅ |
| RES-04 / RES-05 | Sin documentos ISO en el repositorio; redacción propia con cita | ✅ |
| RD-04 | Mínimo de cinco ítems; en guías de gestión e ingeniería, ítems derivados de las tareas | ✅ 6, 6, 7 y 8 ítems |
| RD-06 | IDs únicos, enunciado, evidencia esperada, rol y fuente de cada ítem | ✅ Las listas no tienen columna de código ni de orden de apartado; Alexander los asigna al cargar, a partir de la columna «Proceso / actividad / apartado o tema» |
| RN-07 | Cada ítem pertenece a un solo proceso, para calcular el cumplimiento por proceso | ❌ En 5-6-1 (ítem 07) y 5-6-2 (ítem 08) un mismo ítem mezcla SR.6 y PM.4. En 3-1 y 5-3 se cumple

## 3. Resultados por parte

| Parte | Verificación en ISO (2026-12-06) | Ficha | Lista | Ítems |
|---|---|---|---|---:|
| 29110-3-1 | TR, edición 2 (2020-04), publicada, de pago | Aprobada | Aprobada | 6 |
| 29110-5-3 | TR, edición 1 (2018-01), publicada, de pago; ISO anuncia su reemplazo por ISO/IEC 29110-5-3 | Aprobada | Aprobada | 6 |
| 29110-5-6-1 | TR, edición 1 (2015-12), publicada, gratuita; ISO anuncia su reemplazo | Aprobada (corrección menor de fecha) | En revisión: corrección solicitada | 7 |
| 29110-5-6-2 | TR, edición 1 (2014-08), publicada, gratuita; ISO anuncia su reemplazo | Aprobada (corrección menor de fecha) | En revisión: corrección solicitada | 8 |

Comprobaciones comunes: los 27 IDs son únicos; ninguna celda de las listas está vacía; las cuatro ediciones coinciden con la Tabla 6 de la guía ESPE; las cuatro URL apuntan a la ficha oficial de ISO; no hay documentos ISO en el repositorio.

## 4. Correcciones

| N.º | Parte | Hallazgo | Acción | Responsable | Estado |
|---:|---|---|---|---|---|
| 1 | 3-1 | iTeh Standards figuraba como «vista previa oficial»; es un sitio externo, no ISO | Etiqueta y texto corregidos en la sección 2 | Ariel (revisor) | Resuelta |
| 2 | 5-3 | La sección 2 no mencionaba que ISO anuncia el reemplazo de la edición 2018 | Aviso añadido en «Diferencia entre la edición ESPE y la vigente» | Ariel (revisor) | Resuelta |
| 3 | 5-6-1 | El ítem 05 cubre «SR.3.1 – SR.3.5», pero la ficha indica que SR.3 tiene 7 tareas | Confirmar en el documento y corregir el rango o el número de tareas | Jerson (autor) | Abierta |
| 4 | 5-6-1 | Las tablas citadas (6 a 20) coinciden exactamente con las de la 5-6-2 | Confirmar que corresponden a la 5-6-1 | Jerson (autor) | Abierta |
| 5 | 5-6-1 y 5-6-2 | La fecha de consulta (2026-12-06) es posterior al commit que creó los archivos (2026-12-05) | Registrar la fecha real de consulta | Jerson (autor) | Abierta |
| 6 | Las cuatro | La fila «PR de este archivo» seguía «Pendiente» | Se registró la PR #4, integrada el 2026-12-05 | Ariel (revisor) | Resuelta |
| 7 | 5-6-1 y 5-6-2 | El último ítem (5-6-1-07 y 5-6-2-08) combina SR.6 (proceso SR) y PM.4 (proceso PM); no puede asignarse a un solo proceso (RN-07) | Dividirlo en dos ítems: entrega del producto (SR.6) y cierre del proyecto (PM.4) | Jerson (autor) | Abierta |

## 5. Observaciones no bloqueantes

- **Relación con la Parte 1 (3-1 y 5-3):** las fuentes citan «ISO/IEC 29110-1». En el catálogo esa relación corresponde a las partes 29110-1-1 y 29110-1-2:2024 de la Tabla 6.
- **Cobertura de 5-6-1:** la actividad SR.1 (Iniciación) no tiene un ítem propio. El mínimo de cinco ítems se cumple, pero agregarlo mejoraría la cobertura.
- **Integración en la aplicación (RD-02, PR #8):** las fichas agrupan «Propósito y audiencia» y «Perfil y relación con otras partes» en un solo apartado. Al generar el JSON deben separarse en `purpose`, `audience`, `profiles` y `relationships`. El campo «Base de la información» se toma de «Texto completo consultado legalmente»: sí en 5-6-1 y 5-6-2; resumen público o vista previa en 3-1 y 5-3.

## 6. Decisión

- **Fichas de 3-1, 5-3, 5-6-1 y 5-6-2:** aprobadas para integrarse en la aplicación. En 5-6-1 y 5-6-2 queda pendiente la corrección de la fecha de consulta.
- **Listas de 3-1 y 5-3:** aprobadas para registrarse como revisadas en el servicio.
- **Listas de 5-6-1 y 5-6-2:** se aprueban cuando Jerson resuelva las correcciones 3, 4 y 7 (5-6-1) y 7 (5-6-2).

Revisado por: Ariel Llumiquinga (LT/AN), 2026-12-06.

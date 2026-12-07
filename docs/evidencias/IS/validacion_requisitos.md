# Registro de validación de requisitos (IS.2.4) — ISO-Guía 29110

> **Producto de trabajo ISO/IEC 29110:** Registro de validación de la Especificación de requisitos (actividad IS.2 — Análisis de requisitos de software, tarea IS.2.4 del Perfil Básico).
> **Tarea del proyecto:** TK-004 / J02 (`docs/client-validation`).

## 1. Control del registro

| Campo | Valor |
|---|---|
| Proyecto | ISO-Guía 29110: biblioteca digital, lista de verificación y tablero de estado |
| Documento validado | `docs/requisitos.md` (Versión `0.1`, commit `7fb58cc`, rama `docs/requirements`, PR `#9`) |
| Autor del documento (AN) | Ariel Llumiquinga |
| Verificador técnico (IS.2.3) | Alexander Ñacato (aprobado en PR `#9`) |
| Validador / Cliente interno (CL) | Jerson Llumiquinga M |
| Fecha de validación | 2026-12-06 |
| Resultado de la validación | **Aprobado** |

---

## 2. Escenario de uso y necesidades del cliente verificadas

La validación se realizó desde la perspectiva del **Cliente interno (CL)** representando a una Entidad Muy Pequeña y a su equipo evaluador, comprobando que la especificación cubra el flujo completo de consulta normativa, autoevaluación, seguimiento de brechas y generación de reportes:

1. **Consulta guiada de la familia (M1–M3):** Se confirma que `RF-01` a `RF-04` y `RF-16` cubren la navegación agrupada por tipo de documento, búsqueda insensible a mayúsculas y tildes, mapa gráfico navegable por teclado, navegación secuencial tipo libro (`CA-02.5`) y enlace directo a fuentes oficiales con indicación explícita de acceso (`Gratuito`, `De pago` o `Institucional`) sin redistribuir documentos protegidos.
2. **Registro y evaluación trazable de VSE (M4):** Se confirma que `RF-05` a `RF-08` permiten gestionar organizaciones/proyectos (advirtiendo si superan 25 personas en `CA-05.4`), recordar la organización activa para cumplir el umbral de usabilidad (`RNF-01`), evaluar las 14 partes individuales (separando `29110-5-6-1` y `29110-5-6-2`), registrar `C`, `P`, `NC` y `NA`.
3. **Cálculo, tablero e historial (M5):** Se confirma que `RF-09` a `RF-12`, `RF-14` y `RN-01` a `RN-11` implementan fielmente la fórmula `[(C + 0,5 × P) / (T − NA)] × 100`, calculan independientemente por proceso (`GP`/`IS`) y por norma, listan brechas (`NC` y `P`) con acciones de mejora e incluyen el aviso académico obligatorio (`CA-10.6`).
4. **Reportes, administración y calidad (M6–M7 y RNF):** Se confirma que `RF-13`, `RF-15` y `RNF-01` a `RNF-07` garantizan exportación real a PDF/XLSX, extensibilidad de nuevas familias de normas sin recompilar, persistencia compartida para revisión del docente (`CA-RNF02.2`) y control estricto de permisos por rol en la capa de datos (`CA-RNF03.5`).

---

## 3. Decisión sobre las decisiones pendientes del cliente (DP-01 a DP-09)

Se revisaron las nueve decisiones pendientes planteadas en la Sección 9 de `docs/requisitos.md`. **Se aceptan las 9 propuestas del analista sin modificaciones:**

| ID | Tema de decisión | Decisión del CL | Justificación de negocio / uso |
|---|---|---|---|
| **DP-01** | Autenticación para consultar biblioteca y fichas (M1–M3) | **Aceptada** (se exige iniciar sesión en todo el sistema) | Garantiza trazabilidad de acceso desde el ingreso y cumple `RNF-03`; usuarios de solo consulta utilizan el rol `Consultor`. |
| **DP-02** | Norma con todos los ítems en `No aplica` (`T − NA = 0`) | **Aceptada** (mostrar `—` «Sin ítems aplicables» y excluir del promedio) | Evita errores de división entre cero y evita distorsionar el cumplimiento global de la organización con normas ajenas a su alcance. |
| **DP-03** | Evaluación con ítems respondidos y resultado `0 %` (todos `NC`) | **Aceptada** (asignar estado `En inicio`) | Distingue correctamente una norma sin revisar (`No iniciado`) de una norma ya evaluada donde aún no se cumplen las prácticas (`En inicio`). |
| **DP-04** | Ítems sin responder en evaluaciones parcialmente completadas | **Aceptada** (cuentan en `T` valiendo `0`, mostrando contador de pendientes) | Evita porcentajes artificialmente altos cuando solo se ha respondido una fracción de la lista y mantiene visibilidad del trabajo pendiente. |
| **DP-05** | Exigencia de evidencia para alcanzar el estado `Conforme` | **Aceptada** (exigir al menos una evidencia por cada ítem `C`; sin ella queda en `Casi conforme`) | Asegura rigor auditivo: una VSE no puede declararse lista para evaluación formal (`100 % Conforme`) sin respaldo documental verificable. |
| **DP-06** | Redondeo de porcentajes frente a los rangos de la Tabla 4 | **Aceptada** (intervalos continuos sobre el valor exacto; redondeo a 1 decimal solo visual) | Elimina ambigüedades en fronteras (ej. `39,5 %`) e impide que un `99,6 %` se clasifique erróneamente como `Conforme`. |
| **DP-07** | Alcance del rol `Consultor` en tablero, brechas, historial y reportes | **Aceptada** (acceso permitido en modo estricto de solo lectura) | Permite a integrantes de la VSE o revisores externos consultar diagnósticos y descargar reportes sin riesgo de alterar evaluaciones. |
| **DP-08** | Bloqueo de edición en evaluaciones finalizadas | **Aceptada** (solo lectura al finalizar; nuevos avances en evaluación nueva) | Preserva la integridad histórica (`RF-14`) para comparar objetivamente la evolución de la organización entre auditorías internas. |
| **DP-09** | Cálculo del cumplimiento global por organización | **Aceptada** (promedio simple de las normas evaluadas más recientes; sin estado global de Tabla 4) | Evita que listas extensas (como `29110-5-1-2`) oculten el avance en otras partes y presenta un resumen claro mediante conteo de normas por estado. |

---

## 4. Observaciones y notas de seguimiento

1. **Coherencia con ediciones ISO verificadas (`RD-01`):** Se deja constancia de que la tabla de `RD-01` refleja los años referenciales de la guía académica, mientras que las ediciones vigentes contrastadas en ISO.org (por ejemplo, `29110-3-1:2020` y `29110-5-6-2:2014`) quedan gobernadas por `CA-RD01.2` y registradas en `docs/catalogo/fuentes.md`.
2. **Formatos de evidencia (`CA-08.2`):** Los formatos permitidos (`PDF`, `PNG`, `JPG`, `DOCX`, `XLSX` hasta `10 MB`) son adecuados para los productos de trabajo típicos de GP e IS (actas, cronogramas, matrices de trazabilidad, capturas de pruebas y reportes).
3. **Paso a línea base:** Con la verificación técnica de Alexander Ñacato y la presente validación del cliente interno, se autoriza a actualizar la Sección 9 y Sección 10 de `docs/requisitos.md` (marcando `DP-01` a `DP-09` como *Aceptadas* y el estado del documento como *Validado / Línea base*) e integrar la PR `#9` en `main`.

---

## 5. Firma / conformidad del Cliente Interno

- **Validado por:** Jerson Llumiquinga M. — Rol: Cliente interno (`CL`)
- **Fecha:** 2026-12-06
- **Rama y evidencia:** `docs/client-validation` → `docs/evidencias/IS/validacion_requisitos.md`
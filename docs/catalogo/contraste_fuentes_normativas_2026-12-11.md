# Contraste documental del catálogo ISO/IEC 29110

**Actualización del 12 de diciembre de 2026:** se agregaron versiones orientativas propias para las 14 partes, con 125 preguntas: 47 para 5-1-2, 10 para 5-4 y 68 para las demás. Las versiones anteriores se conservan para mantener las evaluaciones existentes. Las versiones nuevas son preliminares: toman como referencia el alcance público de la norma y no demuestran cobertura íntegra de sus tareas. El conteo original de 102 ítems de este documento corresponde al corte anterior; una instalación nueva contiene 227 ítems en 28 versiones de 14 partes. La comparación léxica con el Grupo 1 está documentada en `comparacion_grupo1_2026-12-12.md`.

**Corte de consulta:** 11 de diciembre de 2026.
**Alcance:** metadatos editoriales del catálogo ISO y estado real de las listas implementadas.
**Resultado:** 14 partes aparecen en la app; las 102 preguntas registradas son listas de trabajo, no una demostración de cobertura completa de cláusulas o tareas.

## Método y límite de verificación

Se cotejó el código y título de las 14 partes con las páginas de catálogo de ISO y se verificaron las ediciones, enmiendas y estados editoriales que se señalan en la tabla. Las preguntas de la app se contaron desde `server/lib/initial_checklists_data.dart` y se compararon con el estado de revisión guardado y las fichas de `docs/catalogo/`.

El catálogo público permite validar identificación, título, edición, estado, alcance resumido y enlaces. Eso no permite demostrar que cada pregunta cubra todas las tareas, productos de trabajo, roles, condiciones y anexos normativos. ISO declara que su material está protegido y restringe expresamente su uso para minería de texto y herramientas de IA sin permiso escrito. Por ello no se utilizó el texto íntegro de ISO para que una IA lo procese. No se copian preguntas del repositorio del Grupo 1; se tomó como referencia únicamente su lista de funciones y la existencia de una administración extensible.

En particular, la lista de 5-1-2 contiene 16 ítems agrupados en 13 rótulos de proceso; no representa por sí sola las tareas detalladas del texto de 93 páginas ni sus anexos. La etiqueta de ficha revisada describe la revisión de la ficha informativa por el equipo, no certifica exhaustividad normativa.

## Estado de las listas cargadas

| Parte | Ítems actuales | Edición o estado editorial comprobado en ISO | Estado de la lista en este proyecto | Siguiente acción de contraste |
|---|---:|---|---|---|
| 29110-1-1 | 5 | Edición 2024 | Preliminar | Revisar conceptos y límites de alcance con copia autorizada. |
| 29110-1-2 | 5 | Edición 2024 | Preliminar | Validar cada término con vocabulario completo autorizado. |
| 29110-2-1 | 5 | Edición 2015 y Amd 1:2022 | Preliminar | Incluir efecto de enmienda y cotejar taxonomía con texto autorizado. |
| 29110-4-1 | 6 | Edición 2018 | Preliminar | Cotejar requisitos del perfil y trazabilidad de cada criterio. |
| 29110-3-1 | 6 | TR 2020 | Revisión de equipo registrada; cobertura de tareas no demostrada | Trazar criterios a cláusulas y resultados de evaluación completos. |
| 29110-3-2 | 5 | Edición 2018 y Amd 1:2025 | Preliminar | Incorporar la enmienda y trazar esquema, roles y decisiones. |
| 29110-5-1-1 | 11 | Edición 2025 | Preliminar | Contrastar actividades, tareas y productos del perfil de entrada. |
| 29110-5-1-2 | 16 | Edición 2025, 93 páginas | Parcial; no exhaustiva | Desglosar PM/SI y anexos A–E con fuente autorizada y revisión humana. |
| 29110-5-1-3 | 6 | TR 2017; sustitución en etapa ISO 60.00 | Preliminar y basada en resumen | Esperar/publicar edición nueva; actualizar lista cuando el texto vigente esté disponible. |
| 29110-5-1-4 | 6 | TR 2018; sustitución en etapa ISO 60.00 | Preliminar y basada en resumen | Revalidar tras publicación de la edición nueva. |
| 29110-5-3 | 6 | TR 2018; sustitución en etapa ISO 60.00 | Revisión de equipo registrada; cobertura de tareas no demostrada | Revalidar frente a la nueva edición en publicación. |
| 29110-5-4 | 8 | Edición 2025 | Preliminar | Cotejar prácticas y límites del enfoque ágil con texto autorizado. |
| 29110-5-6-1 | 8 | TR 2015; sustitución en etapa ISO 60.00 | Preliminar | Actualizar después de publicación de nueva edición. |
| 29110-5-6-2 | 9 | TR 2014; sustitución en etapa ISO 60.00 | Preliminar | Actualizar después de publicación de nueva edición. |

**Conteo comprobable:** 102 ítems en 14 listas; dos revisiones de ficha/lista de equipo no constituyen una comprobación independiente de exhaustividad. El único borrador detallado señalado expresamente (5-1-2) sigue parcial.

## Cambios editoriales que ya se reflejan en la app

- 5-1-1 y 5-1-2 apuntan a las ediciones 2025, que sustituyeron las TR de 2012 y 2011.
- 5-4 apunta a 5-4:2025.
- 3-2 conserva la edición 2018 y registra la Amd 1:2025, que elimina el requisito de recertificación cada tres años.
- Los enlaces de 5-1-3, 5-1-4, 5-3, 5-6-1 y 5-6-2 apuntan a las páginas ISO de las revisiones que están en etapa 60.00 (en publicación); las listas existentes siguen marcadas como preliminares o necesitan revalidación.

## Trazabilidad y controles de la administración

La pantalla **Administración → Normas, apartados e ítems** permite crear una norma, incluir apartados e ítems, consultar las versiones disponibles y clonar una versión para editarla. El servidor exige sesión de administrador y CSRF. Cada cambio crea una versión `preliminar-admin-*`; no modifica las listas históricas que ya tengan evaluaciones y no concede el estado de revisada. La pertenencia de un ítem a una sección se representa en el campo `process` existente.

La transición a `revisada` requiere una revisión documental de persona autorizada y una fuente consultable. La pantalla no ofrece un botón para certificar conformidad normativa. La aplicación sirve para autoevaluación y seguimiento y no emite certificaciones ISO.

## Referencias oficiales consultadas

- [ISO/IEC 29110-1-1:2024](https://www.iso.org/standard/85337.html)
- [ISO/IEC 29110-1-2:2024](https://www.iso.org/standard/85338.html)
- [ISO/IEC 29110-2-1 y Amd 1:2022](https://www.iso.org/standard/62712.html)
- [ISO/IEC 29110-3-1:2020](https://www.iso.org/standard/71951.html)
- [ISO/IEC 29110-3-2:2018/Amd 1:2025](https://www.iso.org/standard/91116.html)
- [ISO/IEC 29110-4-1:2018](https://www.iso.org/standard/67223.html)
- [ISO/IEC 29110-5-1-1:2025](https://www.iso.org/standard/85420.html)
- [ISO/IEC 29110-5-1-2:2025](https://www.iso.org/standard/82669.html)
- [ISO/IEC 29110-5-1-3: en publicación](https://www.iso.org/standard/86298.html)
- [ISO/IEC 29110-5-1-4: en publicación](https://www.iso.org/standard/86299.html)
- [ISO/IEC 29110-5-3: en publicación](https://www.iso.org/standard/86302.html)
- [ISO/IEC 29110-5-4:2025](https://www.iso.org/standard/82668.html)
- [ISO/IEC 29110-5-6-1: en publicación](https://www.iso.org/standard/86341.html)
- [ISO/IEC 29110-5-6-2: en publicación](https://www.iso.org/standard/86342.html)
- [Condiciones y derechos de uso de ISO](https://www.iso.org/terms-conditions.html)

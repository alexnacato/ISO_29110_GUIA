# Documentación editable en LaTeX

Los archivos de esta carpeta son fuentes editables para compilar por separado en un editor LaTeX, incluido Overleaf. Suba juntos los archivos de la carpeta y seleccione como principal `informe.tex`, `manual_usuario.tex`, `manual_tecnico.tex`, `evidencias.tex`, `presentacion.tex` o `contraste_normativo.tex`; compile cada uno con XeLaTeX. Los documentos de texto necesitan `comun.tex` en la misma carpeta. Se utiliza Times New Roman cuando está disponible y una fuente compatible como alternativa. La presentación tiene páginas horizontales para proyectar.

El [guion de exposición de 20 minutos](../guion_demo_en_vivo.md) está en Markdown.

`trazabilidad_aplicacion.tex` y su PDF relacionan requisitos, componentes, pruebas y pendientes. `listas_vigentes.tex` y su PDF contienen las listas iniciales seleccionadas por el servidor; regenere la fuente desde `server/` con `dart run tool/exportar_listas_latex.dart` y compile con XeLaTeX. El documento conserva códigos, preguntas, evidencias, roles y fuentes declaradas del código. Para una base modificada por administración se requiere un contraste adicional.

Estos documentos reflejan el código de la rama de trabajo y no constituyen una aceptación del cliente ni un registro de pruebas que no se hayan realizado. Antes de entregar, contraste cada afirmación con la versión candidata, complete los datos académicos y registre los resultados y aprobaciones reales. La guía de la asignatura, los documentos del equipo y el historial del repositorio son las referencias de alcance.

La matriz de contraste registra las 14 partes, el estado editorial de ISO, el conteo real de ítems y sus límites de cobertura. No declara que las listas cubran todas las tareas normativas. El reporte de ejemplo exigido por la guía debe generarse desde una evaluación persistida en la aplicación; no se reemplaza con una tabla inventada en LaTeX. El repositorio, el sistema accesible y la demostración también son entregables independientes de los PDF. El índice de evidencias explica qué falta para cerrarlos.

Se añadieron `lista_perfil_basico.tex` y `trazabilidad_tabla7.tex`, con sus PDF: contienen las 47 preguntas preliminares y su relación con los temas mínimos de la guía. El índice de evidencias conserva los resultados registrados en su corte original. La revisión de preguntas por parte está en `revision_listas_2026-12-12.md`, incluida en el ZIP.

`listas_originales.tex` y su PDF reúnen las 125 preguntas preliminares nuevas para las 14 partes. El paquete incluye el informe de comparación léxica con el Grupo 1; sus resultados no constituyen un dictamen sobre plagio. El contraste con el texto completo de las normas sigue pendiente.

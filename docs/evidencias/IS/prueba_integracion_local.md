# Prueba de integración local del servicio

**Fecha:** 10 de diciembre de 2026. **Configuración:** copia de trabajo local basada en `3fd2da0`, con cambios sin confirmar. **Prueba ejecutada:** `dart test test/integration_workflow_test.dart`, desde `server/`. **Resultado:** una prueba aprobada.

La prueba utiliza una base SQLite en memoria, datos y credenciales ficticios, y la aplicación HTTP compuesta de Shelf. No accede a una instalación externa ni acredita una demostración en navegador.

| Paso | Esperado | Observado |
|---|---|---|
| Preparar listas, sesión y organización | Crear organización y localizar una lista de 3-1. | Organización creada; lista contiene seis ítems. |
| Guardar una respuesta parcial | Conservar responsable, observación, enlace y acción de mejora. | API responde 200 y la acción aparece en el tablero. |
| Calcular resultados | `(0 + 0,5) / 6 × 100 = 8,333… %`. | El promedio coincide dentro de la tolerancia de la prueba. |
| Exportar | El reporte usa los datos persistidos. | CSV incluye la acción de mejora. |
| Finalizar y reabrir | Bloquear modificaciones posteriores y conservar respuestas. | Finalización 200; cambio posterior 409; la respuesta sigue disponible. |

La prueba comprueba el flujo HTTP y los datos guardados dentro del proceso. No verifica visualización en navegador, instalación en otro equipo ni conformidad normativa completa de las listas.

## Ampliación: archivos de evidencia

**Fecha:** 11 de diciembre de 2026. Se volvió a ejecutar la misma prueba, ampliada para adjuntar un archivo ficticio, listar y descargar su contenido, comprobar el cálculo con un archivo sin enlace y rechazar solicitudes sin sesión, sin CSRF, de consultor, con nombre no permitido o posteriores al cierre. **Resultado:** una prueba aprobada. La prueba se ejecuta en memoria y no demuestra el funcionamiento del selector real del navegador ni la instalación en otro equipo.

## Administración versionada del catálogo

**Fecha:** 12 de diciembre de 2026. `dart test test/catalog_admin_api_test.dart` crea una norma, un apartado y un ítem mediante la API, valida una URL HTTPS y la devuelve como enlace del ítem, comprueba denegación para evaluador y falta de CSRF, rechaza una fuente con esquema `javascript:` y una versión no etiquetada como preliminar, lista lo guardado y confirma que la nueva versión puede seleccionarse en una evaluación. **Resultado:** una prueba aprobada. No modifica versiones anteriores ni les atribuye fecha de revisión.

## Prueba del formulario Flutter

`flutter test --no-pub test/catalog_admin_test.dart` comprueba el formulario para crear norma e ítem, la entrada de la URL oficial y el prefijo de versión preliminar. **Resultado:** una prueba de widget aprobada. Es una prueba automatizada de Flutter, no una prueba manual en navegador.

# Servicio de datos ISO/IEC 29110

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Una evaluación solo se crea con una versión de lista marcada como revisada. Los datos sobreviven al cierre y reapertura de la base. Una respuesta puede ser C, P, NC o NA; cada cambio conserva una sola respuesta vigente y añade un evento de historial en la misma transacción. El motivo NA es opcional y los enlaces de evidencia aceptan HTTP o HTTPS.

El almacén ya permite crear el primer administrador, usuarios con roles administrador/evaluador/consultor, hash Argon2id y sesiones revocables. `SessionApi` implementa las rutas de inicio, consulta y cierre de sesión, con cookie `HttpOnly`/`SameSite`, `Secure` en producción y token CSRF para cerrar la sesión. `EvaluationApi` permite crear y consultar organizaciones y evaluaciones. `AnswerApi` expone ítems, respuestas e historial; `EvidenceApi` permite agregar, listar y eliminar varios enlaces descritos por respuesta. `FileEvidenceApi` permite adjuntar, listar, descargar y eliminar archivos privados. `UserApi` permite al administrador listar, crear, cambiar rol/nombre y desactivar usuarios. Un cambio de rol o desactivación revoca las sesiones del usuario. El servidor comprueba sesión, rol y CSRF antes de escribir; el consultor solo consulta. Flutter permite cargar y descargar archivos de evidencia. Las listas de las 14 partes las aportan y revisan los integrantes asignados antes de importarlas. Las versiones ficticias usadas en pruebas no registran aprobaciones reales del equipo. Las contraseñas de prueba existen solo en los tests; no son cuentas reales.

## Arranque local

La forma más rápida en Windows es ejecutar `powershell -ExecutionPolicy Bypass -File .\scripts\run-local.ps1` desde la raíz del repositorio. Compila Flutter, crea el primer administrador de forma interactiva y sirve la aplicación y la API desde el mismo origen. Los pasos completos, respaldo y prueba en otro equipo están en [`docs/manuales/manual_tecnico.md`](../docs/manuales/manual_tecnico.md).

Desde `server/`, crea el administrador inicial en una terminal. El programa solicita la contraseña sin mostrarla ni ponerla en el historial de comandos. Se permite una sola creación inicial por base de datos.

```powershell
dart pub get
dart run bin/init_admin.dart .\datos.sqlite alexander "Alexander Ñacato"
dart run bin/serve.dart .\datos.sqlite
```

Para servir también la aplicación Flutter desde el mismo origen, compílala y pasa la carpeta al segundo argumento:

```powershell
cd ..\app
flutter build web
cd ..\server
dart run bin/serve.dart .\datos.sqlite ..\app\build\web
```

El servicio escucha solo en `127.0.0.1:8080`. `ISO29110_PORT` permite cambiar el puerto. Detrás de un proxy HTTPS, fija `ISO29110_SECURE_COOKIES=true` y conserva el servicio ligado a la interfaz local. `ISO29110_EVIDENCE_DIR` permite definir el directorio privado de adjuntos; por defecto se usa `datos.sqlite.evidences` junto a la base. Debe quedar fuera de `app/build/web`. El archivo `datos.sqlite` contiene cuentas y evaluaciones: no lo subas a Git. Para respaldar, detén el servicio y copia juntos la base SQLite y el directorio privado de adjuntos. Flutter consulta el catálogo editable, evaluaciones, tablero, reportes y administración desde la API. El despliegue externo y la prueba desde otro equipo siguen pendientes.

La aplicación Flutter solicita inicio de sesión antes de cargar la biblioteca. El servicio protege `assets/assets/catalog.json` y las fichas en `assets/assets/parts/` (rutas de la compilación web) y solo las entrega con una sesión activa. Para probar la app completa, ábrela desde la URL del servicio; `flutter run` por sí solo inicia un servidor de desarrollo sin esta API.

`ScoreCalculator` aplica la fórmula y los casos especiales aceptados por Jerson en la PR #19 (DP-02 a DP-06): pendientes cuentan en el total, todos NA no tienen porcentaje, cero evaluado es «No iniciado», cero con respuestas NC es «En inicio», y 100 % sin evidencia en cada C queda «Casi conforme». La clasificación usa el valor exacto; la interfaz redondea solo para mostrarlo.

`ScoreService` obtiene resultados de las respuestas persistidas. La API ofrece `GET /api/evaluations/{id}/score` y `GET /api/organizations/{id}/score` para usuarios autenticados. El promedio de la organización toma la evaluación más reciente de cada parte y excluye las que no tienen ítems evaluados o aplicables. La respuesta incluye el aviso académico exigido por los requisitos. Al finalizar, se guarda una instantánea del porcentaje y estado de la evaluación.

`GET /api/organizations` enumera las organizaciones guardadas y `GET /api/checklists/reviewed` las versiones realmente registradas como revisadas, con su número de ítems. La interfaz puede mostrar una lista vacía mientras el equipo prepara y aprueba el contenido. Estos endpoints requieren sesión.

`GET /api/evaluations/{id}/answers` devuelve todas las respuestas guardadas para reabrir una lista. Flutter permite iniciar una evaluación de una lista revisada, responder C/P/NC/NA, indicar responsable, observación, motivo NA opcional y un enlace HTTP(S), y consultar el porcentaje actualizado. Las acciones de mejora P/NC se guardan desde el tablero; también se pueden cargar archivos de evidencia.

`GET /api/evaluations/{id}/answers/{itemId}/evidences` enumera los enlaces de una respuesta para usuarios autenticados. `POST` en esa misma ruta agrega un enlace con `url` HTTP(S) y `description` no vacía; `DELETE /api/evaluations/{id}/answers/{itemId}/evidences/{evidenceId}` lo elimina. Las dos escrituras exigen rol administrador/evaluador, token CSRF y evaluación en curso. El cambio de evidencia y el estado calculado de la evaluación se guardan en una misma transacción.

`GET /api/evaluations/{id}/answers/{itemId}/files` enumera los adjuntos de la respuesta. `POST` en la misma ruta recibe JSON con `fileName`, `mediaType`, `description` y `contentBase64`; acepta PDF, PNG, JPG/JPEG, DOCX y XLSX hasta 10 MiB. `DELETE /api/evaluations/{id}/answers/{itemId}/files/{fileId}` quita un adjunto mientras la evaluación está en curso. Ambas escrituras requieren administrador/evaluador y CSRF. `GET /api/evidence-files/{fileId}/download` entrega el archivo solo con sesión autenticada, como descarga y sin caché. El contenido queda fuera del sitio web; el servidor comprueba extensión y tipo declarado, pero no inspecciona la firma interna del archivo.

## Contenido editable M7

`ContentApi` guarda familias, normas, apartados e ítems en SQLite y registra cada cambio con autor y fecha. Las rutas bajo `/api/content/families`, `/api/content/parts`, `/api/content/parts/{id}/sections` y `/api/content/sections/{id}/items` permiten listar y crear; `PUT` y `DELETE` sobre `{id}` actualizan o eliminan cada entidad. Las lecturas requieren sesión; las escrituras requieren administrador y CSRF. Códigos repetidos, campos vacíos, fuentes que no sean HTTPS y fechas inválidas se rechazan. Si una norma o un ítem tiene respuestas, `DELETE` devuelve 409; el administrador puede actualizar `active=false` para ocultarlo sin perder historial.

`POST /api/content/parts/{id}/publish` crea una versión revisada de la lista con los apartados e ítems activos. La versión y su evento de auditoría se guardan juntos en una transacción. Las evaluaciones anteriores siguen apuntando a su versión fija; la pantalla de nuevas evaluaciones recibe la última versión publicada por norma. El contenido inicial de las 14 partes permanece en los activos Flutter hasta que el equipo revise sus fichas; las nuevas normas y las correcciones se leen desde SQLite al abrir la biblioteca o al volver de la administración. El administrador abre **Administración → Administrar contenido** para editar familias y fichas, organizar apartados e ítems y publicar el checklist. La fecha de consulta y la fuente de cada ficha deben corresponder a una consulta real.

Cada respuesta guarda también el porcentaje exacto y el estado de la evaluación en la misma transacción. `POST /api/evaluations/{id}/finalize` exige sesión de administrador/evaluador y CSRF; fija fecha y resultado final, y las respuestas posteriores quedan bloqueadas. Flutter solicita confirmación antes de finalizar y pasa la lista a solo lectura. Al abrir una base SQLite de la versión anterior se añaden las columnas y se calculan los resultados existentes.

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

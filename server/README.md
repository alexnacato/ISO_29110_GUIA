# Servicio de datos

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Se pueden crear evaluaciones con listas revisadas o explícitamente preliminares; la app advierte sobre estas últimas. Los datos sobreviven al cierre y reapertura de la base. Una respuesta puede ser C, P, NC o NA; cada cambio conserva una sola respuesta vigente y añade un evento de historial en la misma transacción. Se puede registrar un motivo de NA, una acción de mejora, enlaces y archivos de evidencia.

El almacén permite crear usuarios con roles administrador/evaluador/consultor, hash Argon2id y sesiones revocables. El servidor comprueba sesión, rol y CSRF antes de escribir; el consultor solo consulta. Las respuestas admiten enlaces y archivos almacenados en SQLite; las contraseñas y datos de prueba de los tests son ficticios. Las listas conservan sus estados de revisión y no deben interpretarse como certificación.

## Arranque local

Desde `server/`, crea el administrador inicial en una terminal. El programa solicita la contraseña sin mostrarla ni ponerla en el historial de comandos. Se permite una sola creación inicial por base de datos.

```powershell
dart pub get
dart run bin/init_admin.dart .\datos.sqlite admin@ejemplo.org "Administrador de prueba"
dart run bin/serve.dart .\datos.sqlite
```

Para servir también la aplicación Flutter desde el mismo origen, compílala y pasa la carpeta al segundo argumento:

```powershell
cd ..\app
flutter build web
cd ..\server
dart run bin/serve.dart .\datos.sqlite ..\app\build\web
```

El servicio escucha solo en `127.0.0.1:8080`. `ISO29110_PORT` permite cambiar el puerto. Detrás de un proxy HTTPS, fija `ISO29110_SECURE_COOKIES=true` y conserva el servicio ligado a la interfaz local. El archivo `datos.sqlite` contiene cuentas, evaluaciones y archivos: no lo subas a Git. Haz una copia de seguridad mientras el servicio esté detenido. Las pantallas de evaluación, tablero, reportes y administración ya consumen la API. El despliegue externo y la comprobación en otro equipo siguen pendientes.

La biblioteca y sus fichas se pueden consultar sin iniciar sesión. Las evaluaciones, organizaciones y administración siguen requiriendo sesión y permisos. Para probar la app completa, ábrela desde la URL del servicio; `flutter run` por sí solo inicia un servidor de desarrollo sin esta API.

`ScoreCalculator` aplica las reglas documentadas en `docs/requisitos.md`: pendientes cuentan en el total, NA se excluye, todos NA no producen porcentaje, y la clasificación usa el valor sin redondear. La pantalla puede redondear únicamente el porcentaje presentado.

`ScoreService` obtiene resultados de las respuestas persistidas. La API ofrece `GET /api/evaluations/{id}/score` y `GET /api/organizations/{id}/score` para usuarios autenticados. El promedio de la organización toma la evaluación más reciente de cada parte y excluye las que no tienen ítems evaluados o aplicables. La respuesta incluye el aviso académico. El resultado se actualiza con las respuestas y el cierre persiste fecha, porcentaje y estado final.

`GET /api/organizations` enumera las organizaciones guardadas y `GET /api/checklists/reviewed` devuelve una sola lista por parte. Para 5-1-2 se selecciona la lista orientativa de 47 preguntas; para las demás partes se prioriza la revisión interna y, si no existe, la preliminar más reciente. `GET /api/admin/catalog` ofrece el catálogo completo a administradores; `POST /api/admin/catalog` crea una nueva versión preliminar con sus normas, apartados (campo `section`/`process`) e ítems. Crear versiones requiere rol administrador, sesión y CSRF. Las versiones existentes se conservan para las evaluaciones históricas. La selección no demuestra cobertura normativa completa.

`GET /api/evaluations/{id}/answers` devuelve las respuestas guardadas. Flutter permite responder C/P/NC/NA, registrar acciones de mejora, enlaces y archivos, y consultar el porcentaje. Los archivos se añaden a una respuesta guardada mediante `POST /api/evaluations/{id}/answers/{itemId}/attachments`: máximo 10 MB, descripción obligatoria y extensiones PDF, PNG, JPG, XLSX o DOCX. La ruta `links` permite varios enlaces HTTP(S) con descripción; archivos y enlaces se pueden eliminar mientras la evaluación está en curso. Las rutas de listado y descarga requieren sesión; las escrituras exigen además rol y CSRF, y se rechazan tras finalizar. El respaldo de SQLite incluye los archivos y enlaces. Los adjuntos previos se conservan aunque no tengan descripción.

`GET /api/evaluations/{id}/report.pdf` y `GET /api/evaluations/{id}/report.csv` descargan el reporte de una evaluación persistida con sesión válida. `GET /api/organizations/{id}/report.pdf` genera el consolidado con promedio, última evaluación por parte y brechas. El CSV usa UTF-8 con BOM, delimitador `;` y coma decimal; al importarlo en una hoja de cálculo seleccione punto y coma si no se separa automáticamente. Se neutralizan campos de texto que puedan interpretarse como fórmulas. Para evaluar una lista preliminar, la interfaz advierte que su cobertura es limitada.

Al iniciar `bin/serve.dart`, se registran las versiones iniciales sin duplicarlas. Las seis revisiones internas documentadas en el PR #33 conservan su fecha y el aviso de validación de contenido pendiente; se suman a las revisiones de 3-1 y 5-3. La versión de 5-1-2 es parcial. Una revisión de equipo no acredita cobertura íntegra de las normas. La carga no sustituye listas existentes.

Cada respuesta guarda también el porcentaje exacto y el estado de la evaluación en la misma transacción. `POST /api/evaluations/{id}/finalize` exige sesión de administrador/evaluador y CSRF; fija fecha y resultado final, y las respuestas posteriores quedan bloqueadas. Al abrir una base SQLite de la versión anterior se añaden las columnas y se calculan los resultados existentes. Flutter ofrece la finalización con confirmación y muestra la evaluación cerrada sin opciones de edición.

## Actualizar una cuenta antigua

Desde **Cuentas y roles**, un administrador puede asignar un correo a una cuenta creada con el identificador anterior. Si el propio administrador necesita actualizar su cuenta y está fuera del sistema, ejecuta este comando desde `server/` con la base de datos existente y el correo de esa persona.

```powershell
dart run bin/migrate_user_email.dart .\datos.sqlite admin admin@ejemplo.org
```

La cuenta conserva su contraseña, rol y datos. Para Docker, usa el comando equivalente en la [guía de Docker Compose](../docs/DOCKER_COMPOSE.md#actualizar-una-cuenta-antigua).

## Pruebas

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

# Servicio de datos (en construcción)

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Una evaluación solo se crea con una versión de lista marcada como revisada. Los datos sobreviven al cierre y reapertura de la base. Una respuesta puede ser C, P, NC o NA; cada cambio conserva una sola respuesta vigente y añade un evento de historial en la misma transacción. NA requiere motivo y un enlace de evidencia debe ser HTTPS.

El almacén ya permite crear el primer administrador, usuarios con roles administrador/evaluador/consultor, hash Argon2id y sesiones revocables. `SessionApi` implementa las rutas de inicio, consulta y cierre de sesión, con cookie `HttpOnly`/`SameSite`, `Secure` en producción y token CSRF para cerrar la sesión. `EvaluationApi` permite crear y consultar organizaciones y evaluaciones. `AnswerApi` expone ítems, respuestas e historial. `UserApi` permite al administrador listar, crear, cambiar rol/nombre y desactivar usuarios. Un cambio de rol o desactivación revoca las sesiones del usuario. El servidor comprueba sesión, rol y CSRF antes de escribir; el consultor solo consulta. Todavía no hay carga de archivos de evidencia ni interfaz conectada a estas rutas. Las listas de las 14 partes las aportan y revisan los integrantes asignados antes de importarlas. Las versiones ficticias usadas en pruebas no registran aprobaciones reales del equipo. Las contraseñas de prueba existen solo en los tests; no son cuentas reales.

## Arranque local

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

El servicio escucha solo en `127.0.0.1:8080`. `ISO29110_PORT` permite cambiar el puerto. Detrás de un proxy HTTPS, fija `ISO29110_SECURE_COOKIES=true` y conserva el servicio ligado a la interfaz local. El archivo `datos.sqlite` contiene cuentas y evaluaciones: no lo subas a Git. Haz una copia de seguridad mientras el servicio esté detenido. Las pantallas de evaluación, tablero, reportes y administración todavía deben conectarse a la API; el despliegue externo sigue pendiente.

La aplicación Flutter solicita inicio de sesión antes de cargar la biblioteca. El servicio protege `assets/assets/catalog.json` y las fichas en `assets/assets/parts/` (rutas de la compilación web) y solo las entrega con una sesión activa. Para probar la app completa, ábrela desde la URL del servicio; `flutter run` por sí solo inicia un servidor de desarrollo sin esta API.

`ScoreCalculator` aplica la fórmula y los casos especiales aceptados por Jerson en la PR #19 (DP-02 a DP-06): pendientes cuentan en el total, todos NA no tienen porcentaje, cero evaluado es «No iniciado», cero con respuestas NC es «En inicio», y 100 % sin evidencia en cada C queda «Casi conforme». La clasificación usa el valor exacto; la interfaz podrá redondear solo para mostrarlo. La PR #19 y la actualización de la línea base de requisitos aún deben integrarse antes de cerrar M5.

`ScoreService` obtiene resultados de las respuestas persistidas. La API ofrece `GET /api/evaluations/{id}/score` y `GET /api/organizations/{id}/score` para usuarios autenticados. El promedio de la organización toma la evaluación más reciente de cada parte y excluye las que no tienen ítems evaluados o aplicables. La respuesta incluye el aviso académico exigido por los requisitos. El porcentaje todavía se recalcula al consultar; falta registrar una instantánea final al cerrar la evaluación.

`GET /api/organizations` enumera las organizaciones guardadas y `GET /api/checklists/reviewed` las versiones realmente registradas como revisadas, con su número de ítems. La interfaz puede mostrar una lista vacía mientras el equipo prepara y aprueba el contenido. Estos endpoints requieren sesión.

`GET /api/evaluations/{id}/answers` devuelve todas las respuestas guardadas para reabrir una lista. Flutter permite iniciar una evaluación de una lista revisada, responder C/P/NC/NA, indicar responsable, observación, motivo NA y enlace HTTPS, y consultar el porcentaje actualizado. La carga de archivos de evidencia y las acciones de mejora siguen pendientes.

Cada respuesta guarda también el porcentaje exacto y el estado de la evaluación en la misma transacción. `POST /api/evaluations/{id}/finalize` exige sesión de administrador/evaluador y CSRF; fija fecha y resultado final, y las respuestas posteriores quedan bloqueadas. Al abrir una base SQLite de la versión anterior se añaden las columnas y se calculan los resultados existentes. El botón de finalización en Flutter todavía debe conectarse.

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

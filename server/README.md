# Servicio de datos (en construcción)

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Una evaluación solo se crea con una versión de lista marcada como revisada. Los datos sobreviven al cierre y reapertura de la base. Una respuesta puede ser C, P, NC o NA; cada cambio conserva una sola respuesta vigente y añade un evento de historial en la misma transacción. NA requiere motivo y un enlace de evidencia debe ser HTTPS.

El almacén ya permite crear el primer administrador, usuarios con roles administrador/evaluador/consultor, hash Argon2id y sesiones revocables. `SessionApi` implementa las rutas de inicio, consulta y cierre de sesión, con cookie `HttpOnly`/`SameSite`, `Secure` en producción y token CSRF para cerrar la sesión. Todavía no hay servidor ejecutable, rutas de datos ni carga de archivos de evidencia; esas rutas se exponen solo cuando la autorización de cada operación esté implementada. Las listas de las 14 partes las aportan y revisan los integrantes asignados antes de importarlas. Las versiones ficticias usadas en pruebas no registran aprobaciones reales del equipo. Las contraseñas de prueba existen solo en los tests; no son cuentas reales.

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

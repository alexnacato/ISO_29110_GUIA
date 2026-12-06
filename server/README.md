# Servicio de datos (en construcción)

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Una evaluación solo se crea con una versión de lista marcada como revisada. Los datos sobreviven al cierre y reapertura de la base. Una respuesta puede ser C, P, NC o NA; cada cambio conserva una sola respuesta vigente y añade un evento de historial en la misma transacción. NA requiere motivo y un enlace de evidencia debe ser HTTPS.

Todavía no hay API HTTP, cuentas ni carga de archivos de evidencia; el almacenamiento no se expone a la red hasta implementar autenticación y autorización. Las listas de las 14 partes las aportan y revisan los integrantes asignados antes de importarlas. Las versiones ficticias usadas en pruebas no registran aprobaciones reales del equipo.

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

# Servicio de datos (en construcción)

Este paquete implementa la persistencia de organizaciones, versiones de lista y evaluaciones en SQLite. Una evaluación solo se crea con una versión de lista marcada como revisada. Los datos sobreviven al cierre y reapertura de la base.

Todavía no hay API HTTP ni cuentas; el almacenamiento no se expone a la red hasta implementar autenticación y autorización. Las listas de las 14 partes las aportan y revisan los integrantes asignados antes de importarlas. El método de prueba `registerReviewedChecklist` usa una versión ficticia y no registra una aprobación real del equipo.

Desde esta carpeta, con el SDK de Dart disponible:

```powershell
dart pub get
dart test
dart analyze
```

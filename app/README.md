# Aplicación Flutter Web

La pantalla inicial muestra las 14 partes individuales de la Tabla 6 de la guía ESPE, agrupadas y con búsqueda por código o título. El mapa presenta los grupos de la familia y permite abrir cada parte. El índice se carga desde `assets/catalog.json`; las 14 fichas informativas se cargan desde `assets/parts/` y muestran su contenido, fuente oficial, fecha de consulta y tipo de acceso. Diez fichas están aprobadas (3-1, 4-1, 5-1-1, 5-1-2, 5-1-3, 5-1-4, 5-3, 5-4, 5-6-1 y 5-6-2) y cuatro muestran un aviso de revisión pendiente (1-1, 1-2, 2-1 y 3-2). Las listas de verificación se habilitan por separado cuando el equipo aprueba su versión; las listas 5-6-1 y 5-6-2 aún esperan la comprobación final de Ariel.

Cada ficha JSON contiene `code`, `edition`, `introduction`, `purpose`, `audience`, `profiles`, `content`, `relationships`, `citation`, `sourceUrl` (HTTPS), `consultedOn`, `access` (`free`, `paid` o `institutional`) y `reviewStatus` (`approved` o `pending`). Alexander integra las fichas; Ariel verifica las pendientes y Jerson comprueba en la app los enlaces y la navegación.

Para regenerar las 14 fichas desde los documentos del equipo, ejecute `powershell -NoProfile -ExecutionPolicy Bypass -File app/tool/build_catalog_parts.ps1` desde la raíz del repositorio.

Desde esta carpeta:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

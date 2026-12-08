# Aplicación Flutter Web

La pantalla inicial muestra las 14 partes individuales de la Tabla 6 de la guía ESPE, agrupadas y con búsqueda por código o título. El mapa presenta los grupos de la familia y permite abrir cada parte. El índice se carga desde `assets/catalog.json`. Las fichas revisadas se añaden como archivos `assets/parts/29110-<código>.json` y se registran en `assets/parts/index.json`; solo entonces la app muestra sus campos, fuente oficial y tipo de acceso. Las partes sin ficha aprobada muestran su estado pendiente. Ya están cargadas las cuatro fichas informativas aprobadas: 3-1, 5-3, 5-6-1 y 5-6-2. Las listas de verificación de 5-6-1 y 5-6-2 siguen pendientes de la comprobación final de Ariel y se incorporarán al servicio cuando se aprueben.

Cada ficha JSON contiene `code`, `edition`, `introduction`, `purpose`, `audience`, `profiles`, `content`, `relationships`, `citation`, `sourceUrl` (HTTPS), `consultedOn` y `access` (`free`, `paid` o `institutional`). Alexander integra las fichas después de la revisión del autor y de Ariel. Jerson comprueba en la app los enlaces y la navegación.

Para regenerar las cuatro fichas desde los documentos del equipo, ejecute `powershell -NoProfile -ExecutionPolicy Bypass -File app/tool/build_catalog_parts.ps1` desde la raíz del repositorio.

Desde esta carpeta:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

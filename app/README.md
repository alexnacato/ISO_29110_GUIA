# Aplicación Flutter Web

La pantalla inicial muestra las 14 partes individuales de la Tabla 6 de la guía ESPE, agrupadas y con búsqueda por código o título. El mapa presenta los grupos de la familia y permite abrir cada parte. El índice se carga desde `assets/catalog.json`. Las fichas revisadas se añaden como archivos `assets/parts/29110-<código>.json` y se registran en `assets/parts/index.json`; solo entonces la app muestra sus campos, fuente oficial y tipo de acceso. Mientras no haya fichas revisadas, muestra su estado pendiente. El índice de fichas está vacío hasta que Ariel revise fuentes y contenido.

Cada ficha JSON contiene `code`, `edition`, `introduction`, `purpose`, `audience`, `profiles`, `content`, `relationships`, `citation`, `sourceUrl` (HTTPS), `consultedOn` y `access` (`free`, `paid` o `institutional`). Alexander integra las fichas después de la revisión del autor y de Ariel. Jerson comprueba en la app los enlaces y la navegación.

Desde esta carpeta:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

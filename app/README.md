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

## Reportes M6

En **Evaluaciones guardadas**, el botón PDF de cada evaluación descarga un reporte con organización, norma, fecha, evaluador, cumplimiento por proceso, brechas y acciones. En el **Tablero**, el botón PDF de la barra superior genera el consolidado de la organización con la evaluación más reciente de cada norma. Los porcentajes y estados proceden de los mismos endpoints que usa el tablero. La generación incluye fecha y usuario de exportación, aviso académico y nombre de archivo con organización, norma y fecha. Cualquier rol con sesión activa, incluido consultor, puede exportar sin cambiar datos.

Los PDF incorporan [Noto Sans](https://github.com/notofonts/noto-fonts) desde `assets/fonts/` para mostrar tildes y ñ sin descargar fuentes durante el uso; su licencia SIL OFL 1.1 está en `assets/fonts/OFL.txt`. Los reportes de muestra de las pruebas usan datos ficticios; el reporte final de entrega debe generarse desde una evaluación real guardada en el sistema.

## Administración M7

El botón **Administración** aparece solo para el rol administrador. La pantalla permite registrar una cuenta con correo como identificador de inicio de sesión, nombre, rol y contraseña inicial; también permite cambiar nombre, rol y estado activo. Las escrituras usan el token CSRF y el servidor vuelve a comprobar el rol. El administrador actual no puede desactivarse ni quitarse su rol. La gestión de familias, normas, apartados e ítems se incorpora en el siguiente incremento.

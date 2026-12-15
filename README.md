# ISO-Guía 29110

Proyecto académico de Aseguramiento de la Calidad del Software de la Universidad de las Fuerzas Armadas ESPE. La aplicación reúne una biblioteca pública de 14 partes de la familia ISO/IEC 29110 y un flujo de autoevaluación con listas, evidencias, tablero y reportes. Los resultados sirven para identificar brechas y acciones de mejora en el ejercicio académico.

## Entregables finales

El [índice de entrega](entrega/Entregables_ISO_Guia_29110_cca7a0c/00_Indice_de_entrega.pdf) organiza los siete entregables. La [carpeta de entrega](entrega/Entregables_ISO_Guia_29110_cca7a0c/) incluye el código fuente de la versión demostrada, la guía de instalación, el informe técnico, las evidencias GP/IS, los manuales, los reportes de ejemplo y la presentación con su guion. El código y las capturas del paquete corresponden a `cca7a0c`.

## Arranque rápido · demo con datos precargados

Necesitas Git, Docker Desktop con Docker Compose y un navegador. Abre Docker Desktop y espera a que esté iniciado. Si ya tienes el repositorio, abre PowerShell en su carpeta raíz y omite los dos primeros comandos.

```powershell
git clone https://github.com/alexnacato/ISO_29110_GUIA.git
cd ISO_29110_GUIA
docker compose -f compose.demo.yaml up -d --build
docker compose -f compose.demo.yaml ps
```

La primera compilación descarga los componentes necesarios y puede tardar. Cuando el servicio esté en ejecución, abre [http://127.0.0.1:8082](http://127.0.0.1:8082) en ese mismo computador.

1. Explora la biblioteca y el mapa sin iniciar sesión. Busca `29110-5-1-2` para abrir la ficha y consultar la estructura de las 47 preguntas de la lista orientativa del Perfil Básico.
2. Usa las cuentas ficticias de la [guía de la demo](docs/guia_demo_precargada.md#cuentas-de-la-demostración) para abrir **Mesa de Ayuda ESPE Demo**. Como Leidy puedes continuar el borrador. Como Jerson puedes consultar el corte finalizado y descargar su reporte.
3. Para la exposición, sigue el [guion de 20 minutos](docs/guion_demo_en_vivo.md). El escenario precargado, su enunciado y sus evidencias son ficticios.

Si la página no abre, comprueba el puerto en la salida de `ps` y revisa los mensajes del servicio. Para detener la demo conservando el volumen, ejecuta `down` sin opciones adicionales.

```powershell
docker compose -f compose.demo.yaml logs --tail=50 app
docker compose -f compose.demo.yaml down
```

## Ensayo separado de la exposición

Para guardar respuestas, probar adjuntos o finalizar una evaluación sin alterar la demo de exposición, levanta un ensayo con nombre propio y puerto libre. Desde la raíz del repositorio:

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\iniciar-ensayo.ps1 -Nombre leidy -Puerto 18085
```

Abre [http://127.0.0.1:18085](http://127.0.0.1:18085). El nombre identifica el proyecto de Compose y su volumen. Reutiliza el mismo nombre para conservar el avance. Usa otro nombre y otro puerto disponible si quieres partir de los datos precargados. Para detener ese ensayo conservando sus datos:

```powershell
docker compose -f compose.demo.yaml -p iso29110_ensayo_leidy down
```

La [guía de la demo](docs/guia_demo_precargada.md) incluye el recorrido completo por roles y los requisitos para restaurar una copia guardada.

## Instalación local desde una base nueva

Para iniciar con una base independiente, usa `compose.yaml`. Ejecuta el inicializador una vez por base. La terminal solicita una contraseña de al menos 12 caracteres sin mostrarla al escribir.

```powershell
docker compose build
docker compose run --rm app dart run bin/init_admin.dart /data/datos.sqlite admin@ejemplo.org "Administrador"
docker compose up -d
docker compose ps
```

Abre [http://127.0.0.1:8080](http://127.0.0.1:8080) e inicia sesión con el correo y la contraseña creados en esa instalación. La [guía de Docker Compose](docs/DOCKER_COMPOSE.md) explica cómo cambiar el puerto y actualizar cuentas antiguas a correo.

## Compilación y pruebas con los SDK

La compilación con Docker ya instala Flutter y Dart. Para trabajar directamente con los SDK, usa las versiones que fija el [Dockerfile](Dockerfile) y ejecuta estos comandos en PowerShell desde la raíz del repositorio:

```powershell
cd app
flutter pub get
flutter analyze
flutter test
flutter build web --release

cd ..\server
dart pub get
dart analyze
dart test
```

La compilación genera `app/build/web/`. Para ejecutar el flujo integrado fuera de Docker, sigue el [arranque del servicio Dart](server/README.md#arranque-local). El servicio puede servir la interfaz compilada y la API desde la misma dirección. Consulta también la [guía de la aplicación Flutter](app/README.md).

## Organización del proyecto

| Ruta | Contenido |
| --- | --- |
| [`app/`](app/) | Interfaz Flutter Web y pruebas de interfaz. |
| [`server/`](server/) | Servicio HTTP Dart/Shelf, persistencia SQLite y pruebas. |
| [`docs/`](docs/) | Planificación, requisitos, diseño, documentación del catálogo y evidencias GP/IS. |
| [`scripts/`](scripts/) | Arranque de ensayos y restauración de una demo guardada. |
| [`output/pdf/`](output/pdf/) | Enunciado y evidencias ficticias cargadas en la demo. |
| [`entrega/`](entrega/) | Paquete final identificado por versión. |

### Documentación del producto

- [Requisitos](docs/requisitos.md), [diseño](docs/diseno_software.md) y [trazabilidad](docs/trazabilidad.md).
- [Plan de proyecto](docs/plan_proyecto.md) y [guía operativa del equipo](docs/GUIA_OPERATIVA_EQUIPO.md).
- [Fuentes del catálogo](docs/catalogo/fuentes.md), [selección de listas y límites](docs/catalogo/seleccion_listas_evaluacion.md) y [listas vigentes](docs/latex/listas_vigentes.pdf).

Las evaluaciones conservan la versión de lista que utilizaron. Las listas preliminares cubren los ítems disponibles. Los reportes de una evaluación se exportan en PDF, XLSX y CSV, y el tablero ofrece un PDF consolidado por organización.

## Equipo

- **Alexander Ñacato** · Diseño y programación.
- **Leidy Saraguro** · Gestión del proyecto y apoyo en pruebas.
- **Jerson Llumiquinga** · Cliente interno y pruebas.
- **Ariel Llumiquinga** · Liderazgo técnico y análisis.

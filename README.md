# Guía interactiva ISO/IEC 29110

Proyecto académico de Aseguramiento de la Calidad de Software (ESPE). El equipo desarrollará una aplicación Flutter Web para consultar las partes de la familia ISO/IEC 29110 y apoyar una evaluación documentada.

## Estado

El repositorio contiene la biblioteca Flutter Web, un servicio Dart con SQLite, evaluaciones, tablero y exportación PDF y CSV de respuestas persistidas. Cada parte presenta una sola lista para nuevas evaluaciones; las evaluaciones existentes conservan la versión utilizada. En el Perfil Básico se utiliza la lista orientativa más detallada, pendiente de contraste normativo; en las demás partes se prioriza la revisión interna cuando existe. Véase [la selección y sus límites](docs/catalogo/seleccion_listas_evaluacion.md). Se adjuntan archivos de hasta 10 MB y enlaces con descripción a respuestas guardadas. La administración permite gestionar usuarios y crear o clonar versiones preliminares de normas, apartados e ítems. La app es una herramienta de autoevaluación académica, no de certificación.

La [matriz de trazabilidad](docs/trazabilidad.md) relaciona requisitos, pantallas, código, pruebas y pendientes. Las [listas vigentes](docs/latex/listas_vigentes.pdf) se generan a partir de los datos iniciales del servidor; las versiones modificadas por administración requieren comprobación adicional.

La biblioteca y sus fichas se pueden explorar sin iniciar sesión. Para acceder a las funciones protegidas, inicia sesión con correo y contraseña. La contraseña inicial se puede seguir usando. Si una cuenta antigua todavía tiene un identificador sin correo, asígnale un correo con el procedimiento de la guía del servidor. [Actualizar una cuenta antigua](server/README.md#actualizar-una-cuenta-antigua)

Para instalar y ejecutar el servicio y la aplicación, consulte [server/README.md](server/README.md) y [app/README.md](app/README.md). Los borradores editables del informe y los manuales están en [docs/latex](docs/latex/README.md).

## Equipo

Para la exposición, abran el [guion de 20 minutos con los campos para copiar](docs/guion_demo_en_vivo.md).

Con Docker iniciado, ejecuta `docker compose -f compose.demo.yaml up -d --build` desde la raíz del repositorio y abre la [demostración local](http://127.0.0.1:8082/). Las cuentas, los PDF y el recorrido por roles están en la [guía de la demostración](docs/guia_demo_precargada.md).

Para practicar con un contenedor y una base propios, usa el [arranque de un ensayo aislado](docs/guia_demo_precargada.md#crear-una-copia-de-ensayo-aislada).

- Alexander Ñacato: diseño y programación.
- Leidy Saraguro: gestión del proyecto y apoyo en pruebas.
- Jerson Llumiquinga: cliente interno y pruebas.
- Ariel Llumiquinga: liderazgo técnico y análisis.

## Organización prevista

- `app/`: aplicación Flutter y pruebas.
- `docs/`: requisitos, planificación y evidencias GP/IS.
- `scripts/`: comprobaciones del proyecto.
- `entrega/`: archivos finales revisados.

Cada integrante aportará cambios propios mediante ramas por tarea y Pull Requests.

## Plan de trabajo

La [ruta de entregables y cronograma relativo](docs/ROADMAP.md) relaciona las tareas de los cuatro integrantes con los criterios de la rúbrica. Es una propuesta que el equipo debe revisar y ajustar según su disponibilidad real.

La [guía operativa del equipo](docs/GUIA_OPERATIVA_EQUIPO.md) detalla ramas, commits previstos, responsabilidades, pruebas y evidencias desde el inicio hasta la entrega. También señala las decisiones que requieren validación del docente o del cliente interno.

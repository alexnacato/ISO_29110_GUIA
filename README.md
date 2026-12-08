# Guía interactiva ISO/IEC 29110

Proyecto académico de Aseguramiento de la Calidad de Software (ESPE). La aplicación Flutter Web permite consultar el catálogo, crear evaluaciones con evidencia, revisar resultados y exportar reportes PDF. El servicio Dart guarda los datos en SQLite y aplica permisos de administrador, evaluador y consultor.

## Estado de la versión candidata

La interfaz y el servicio se desarrollan en PRs consecutivas. Esta rama agrega el arranque local y el manual técnico sobre la administración M7. El contenido de normas y listas que aún aparezca en revisión requiere la verificación de fuentes y las pruebas reales asignadas al equipo. La instalación compartida desde otro equipo y la aceptación final todavía no se han registrado.

## Inicio rápido en Windows

Instala Flutter (con Dart) y Git. Desde la raíz del repositorio, donde están `app/`, `server/` y `scripts/`, ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-local.ps1
```

En el primer arranque, introduce una contraseña de al menos 12 caracteres para `alexander`. Abre la URL `http://127.0.0.1:8080` que imprime el script e inicia sesión. Mantén la terminal abierta; **Ctrl+C** detiene el servicio. Usa `-SkipBuild` en arranques posteriores si no cambió Flutter.

La base y los adjuntos quedan en `data/`, fuera de la compilación web e ignorados por Git. Lee el [manual técnico](docs/manuales/manual_tecnico.md) para instalar en otro equipo, cambiar la ubicación de datos, respaldar, restaurar y comprobar permisos. La [guía del servidor](server/README.md) describe la API.

## Uso básico

El administrador puede crear usuarios y administrar familias, fichas, apartados e ítems desde **Administración → Administrar contenido**. Para que una lista pueda evaluarse, debe tener ítems activos y publicarse como una versión de checklist. El evaluador registra respuestas C, P, NC o NA y sus evidencias. El consultor accede en modo de lectura. **Historial y comparación** muestra el cambio de cumplimiento, estado y respuestas entre dos evaluaciones de la misma norma. Los reportes se generan desde las evaluaciones y resultados guardados.

## Comprobaciones de código

```powershell
cd app
flutter pub get
flutter analyze
flutter test
flutter build web
cd ..\server
dart pub get
dart analyze
dart test
```

La [ruta de entregables y cronograma](docs/ROADMAP.md) asigna el desarrollo, las revisiones y las evidencias. Las cuentas de prueba y sus contraseñas se entregan por un canal privado; nunca se suben al repositorio.

## Equipo

- Alexander Ñacato: diseño, implementación, instalación y manual técnico.
- Leidy Saraguro: gestión del proyecto e integración de la entrega.
- Jerson Llumiquinga: cliente interno, pruebas y manual de usuario.
- Ariel Llumiquinga: requisitos y revisión técnica.

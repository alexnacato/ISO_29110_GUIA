# Manual técnico — Guía ISO/IEC 29110

**Responsable del borrador:** Alexander Ñacato (diseño e implementación).

**Estado:** candidato para revisión técnica de Ariel y prueba de instalación de Jerson.
**Versión:** rama `feat/deployment-candidate`, basada en M7. Registrar aquí el commit de entrega cuando se integre.

## 1. Alcance y arquitectura

La interfaz se compila con Flutter Web. El servicio Dart sirve esa compilación y ofrece la API desde el mismo origen. SQLite conserva cuentas, sesiones, fichas editables, versiones de checklist, organizaciones, evaluaciones, respuestas, auditoría y acciones de mejora. Los archivos adjuntos se guardan en un directorio privado separado del sitio web. El navegador debe abrir la dirección del servicio, no la del servidor de desarrollo de Flutter.

| Componente | Ubicación | Función |
|---|---|---|
| Interfaz | `app/lib/`, `app/assets/` | Catálogo, evaluación, tablero, reportes y administración. |
| Servicio | `server/lib/`, `server/bin/` | API, roles, sesiones, cálculo, SQLite y archivos. |
| Compilación | `app/build/web/` | Archivos web generados; se pueden reconstruir. |
| Datos locales | `data/datos.sqlite` | Estado persistente; no se versiona. |
| Adjuntos locales | `data/datos.sqlite.evidences/` | Evidencias privadas; se respaldan junto con la base. |

## 2. Requisitos previos

- Windows con PowerShell y acceso a los comandos `flutter`, `dart` y `git` desde una terminal nueva.
- SDK Flutter y Dart compatibles con las restricciones de `app/pubspec.yaml` y `server/pubspec.yaml` (Dart 3.13.7 o posterior dentro de la misma versión principal).
- Puerto local 8080 disponible o selección de otro con `-Port`.
- Espacio para dependencias, compilación web, base SQLite y evidencias.

Comprueba los comandos con `flutter --version`, `dart --version` y `git --version`. Ejecuta `flutter doctor` si Flutter informa una instalación incompleta. Para esta versión web no se necesita Android Studio ni emulador.

## 3. Instalación y primer arranque en Windows

1. Clona el repositorio o abre la copia de la rama candidata. En PowerShell, sitúate en la raíz que contiene `app/`, `server/` y `scripts/`.
2. Ejecuta:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\run-local.ps1
   ```

3. En el primer arranque, el script compila Flutter, resuelve las dependencias del servidor y solicita en la terminal una contraseña inicial de al menos 12 caracteres. La cuenta inicial se llama `alexander`. La contraseña no se muestra ni se escribe en Git.
4. Cuando aparezca la dirección, abre `http://127.0.0.1:8080` en el navegador e inicia sesión.
5. Para detener el servicio, vuelve a la terminal y pulsa **Ctrl+C**.

El script crea `data/` dentro del repositorio. Esta carpeta está ignorada por Git. Si prefieres guardar los datos fuera del repositorio, usa una ruta propia:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-local.ps1 -DataDirectory "D:\ISO29110-datos" -Username admin -DisplayName "Administrador de prueba" -Port 8090
```

En arranques posteriores, puedes reutilizar la compilación existente:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-local.ps1 -SkipBuild
```

Quita `-SkipBuild` cuando cambie el código de Flutter. Si la primera creación de la cuenta se interrumpió y quedó una base sin administrador, ejecuta el script con `-InitializeAdmin`. Esa opción solo funciona cuando todavía no existe ninguna cuenta en la base; no reemplaza contraseñas existentes.

## 4. Comprobación funcional de la instalación

1. Abre la dirección indicada por el script e inicia sesión como administrador.
2. Entra en **Administración → Administrar contenido**. Comprueba que se muestran las familias y las 14 partes iniciales del catálogo.
3. Crea una familia y una norma de prueba con fuente HTTPS y **fecha real de consulta**. Añade un apartado y un ítem, y publica el checklist.
4. Vuelve al catálogo: la norma debe aparecer sin volver a compilar Flutter.
5. Crea una organización y una evaluación para esa norma; responde un ítem, cierra sesión y vuelve a entrar. Comprueba que la respuesta se conserva.
   Cuando termines, pulsa **Finalizar evaluación**, confirma el cierre y comprueba que la lista queda en solo lectura. El avance posterior se registra en una evaluación nueva.
   Desde **Evaluaciones guardadas → Historial y comparación**, abre dos evaluaciones de la misma norma y comprueba sus fechas, evaluadores, porcentajes, estados y cantidades de C/P/NC/NA. La comparación debe coincidir con los datos guardados.
6. Crea cuentas separadas de evaluador y consultor desde la administración. El evaluador puede escribir en su evaluación; el consultor solo puede consultar. Jerson registra los resultados reales y cualquier defecto.

**Prueba en otro equipo:** Ariel o Jerson debe repetir los pasos de instalación en otro Windows con la misma revisión de Git y anotar fecha, duración, comandos, resultado y correcciones al manual. La dirección `127.0.0.1` solo funciona en el equipo que ejecuta el servicio. Ver el mismo dato desde otro equipo requiere una instancia compartida detrás de HTTPS; registrar su URL y prueba cuando exista. No se considera comprobado por instalar dos bases locales independientes.

## 5. Actualización, respaldo y restauración

Para actualizar, detén el servicio, conserva `data/`, cambia a la revisión aprobada y vuelve a ejecutar `run-local.ps1` sin `-SkipBuild`. La base se abre con las migraciones que implementa el servicio. Antes de actualizar, crea un respaldo.

Para respaldar, detén el servicio y copia **juntos** `datos.sqlite` y `datos.sqlite.evidences/` a una ubicación privada. Para restaurar, detén el servicio, reemplaza ambos por el respaldo correspondiente e inicia de nuevo. No pongas la base ni los adjuntos dentro de `app/build/web/`, no los subas a Git y no envíes contraseñas por una PR.

## 6. Pruebas de código

Desde `app/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build web
```

Desde `server/`:

```powershell
dart pub get
dart analyze
dart test
```

Registra la revisión de Git y el resultado de cada comando en la evidencia IS.4. Las pruebas automatizadas comprueban código y API; la instalación en otro equipo y la aceptación necesitan ejecución y registro por el equipo.

## 7. Incidencias frecuentes

| Síntoma | Comprobación y acción |
|---|---|
| `flutter` o `dart` no se reconoce | Instala el SDK y abre una terminal nueva; comprueba `flutter --version` y `dart --version`. |
| El puerto está ocupado | Vuelve a ejecutar con `-Port 8090` y abre esa dirección. |
| No existe `index.html` | Ejecuta sin `-SkipBuild` para compilar Flutter Web. |
| El navegador muestra solo una pantalla de desarrollo | Abre la URL que imprime el servicio Dart; `flutter run` no incluye la API. |
| No aparece el checklist al crear una evaluación | El administrador debe agregar ítems activos y publicar una versión desde M7. |
| La cuenta inicial ya existe | No repitas `-InitializeAdmin`; inicia sesión o pide a un administrador activo que gestione usuarios. |
| Faltan evidencias tras restaurar | Comprueba que la base y el directorio de adjuntos pertenecen al mismo respaldo. |

## 8. Pendientes para la entrega final

- Ariel revisa seguridad, arquitectura y estos pasos; Jerson ejecuta la instalación y los casos de uso en otro equipo.
- Alexander corrige los defectos confirmados, identifica la versión aprobada y añade el resultado real de la instalación a `entrega/02_sistema.md`.
- Leidy integra el manual técnico revisado y el manual de usuario de Jerson en el PDF de entrega. Las cuentas y la URL de prueba se entregan al docente por un canal privado cuando existan.

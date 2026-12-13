# Revisión del diseño frente a la implementación (IS.3)

| Campo | Registro |
|---|---|
| Revisor | Ariel Llumiquinga (LT/AN) |
| Autor del diseño | Alexander Ñacato (DIS/PR) |
| Fecha | 13 de diciembre de 2026 |
| Documento revisado | [`docs/diseno_software.md`](../../diseno_software.md), versión del 7 de diciembre de 2026 (PR #10) |
| Implementación contrastada | PR #60, commit `ce39d20` |
| Método | Lectura sección por sección del diseño y comprobación en el código del servidor (`server/lib/`), de la app (`app/lib/`) y del esquema SQLite. Se usan además los resultados de la [prueba funcional](prueba_instalacion_ariel.md) (PR #61), la [revisión de seguridad y accesibilidad](revision_seguridad_accesibilidad.md) (PR #62) y la [matriz de trazabilidad](../../trazabilidad.md) (PR #63) |

## 1. Resultado por sección del diseño

| § | Decisión de diseño | Implementación observada | Resultado |
|---|---|---|---|
| 1 | Flutter Web, servicio Dart con Shelf, SQLite fuera de los archivos estáticos | Así está construido. `datos.sqlite` se pasa como argumento y la compilación web se sirve aparte | Conforme |
| 1 | Contraseñas con Argon2id; sesiones con token aleatorio guardado como hash, en cookie `HttpOnly` y `SameSite`; `Secure` con HTTPS; CSRF en toda escritura | Igual (`auth_store.dart`, `session_api.dart`, `request_security.dart`) | Conforme |
| 1 | El contenido de normas se consulta desde la base; una ficha o ítem nuevo aparece sin recompilar el cliente | Los **ítems** y versiones de lista sí están en la base. Las **partes y fichas** se cargan desde `app/assets/` | **Desviación D2** |
| 1 | Los JSON iniciales solo se importan cuando el contenido está revisado; una importación repetida no duplica | No hay duplicados al reiniciar (`initial_checklists_test.dart`). Pero se instalan y quedan vigentes listas preliminares sin revisar | **Desviación D3** |
| 2 | Tres capas: la interfaz no decide permisos ni calcula resultados definitivos | El cálculo y los permisos están solo en el servidor. En `app/lib/` no hay cálculo de porcentaje; tablero y reporte usan el mismo `ScoreCalculator` | Conforme |
| 2 | Datos en SQLite y en un **directorio privado de evidencias** | Las evidencias se guardan como BLOB dentro de SQLite (`answer_attachments`); el directorio se eliminó en la PR #60 | **Desviación D1** |
| 2 | Configuración por variables documentadas, sin secretos | `ISO29110_PORT`, `ISO29110_BIND_ADDRESS`, `ISO29110_SECURE_COOKIES` y rutas por argumento. Sin secretos en el repositorio (PR #62) | Conforme |
| 3.1 | Inicio de sesión obligatorio (DP-01) | La biblioteca y las fichas son públicas | **Desviación D7** |
| 3.1 | Búsqueda en código, título y contenido, sin distinguir mayúsculas ni tildes; «Ficha en revisión» sin enlace | Implementado y probado (`catalog_page_test.dart`, `catalog_part_details_test.dart`) | Conforme |
| 3.2 | Organización con advertencia por encima de 25 personas y perfil objetivo de una lista fija | Implementado (F4) | Conforme |
| 3.2 | Evaluación con versión fija de lista; historial de cada cambio; evaluación finalizada inmutable | Implementado (`checklist_version_id` fijo, `answer_history`, 409 tras finalizar) | Conforme |
| 3.2 | Varias evidencias por respuesta, **cada una con descripción** | Varios archivos por respuesta, sin descripción, sin borrado y un solo enlace | **Desviación D4** |
| 3.3 | Fórmula, DP-02 a DP-06 y DP-09; brechas con acción de mejora | Implementado y verificado (F7, F8, F10). El tablero asigna además un estado a la organización (contra RN-08) | Conforme con observación |
| 3.4 | Reporte desde una evaluación guardada, con el mismo cálculo que el tablero | Mismo cálculo. Formato CSV (RF-13 pide PDF o XLSX) | **Desviación D8** |
| 3.5 | Administración de usuarios, normas, apartados e ítems; **cambios auditados** | Gestión de usuarios completa. El contenido se gestiona solo como versiones preliminares nuevas. No queda registro de autor y fecha de los cambios de usuarios ni de la creación de versiones | **Desviación D5** |
| 4 | Entidades Usuario, Sesión, Parte, Fuente, Apartado/Ítem, Organización, Evaluación, Respuesta, Evento y Evidencia | Existen 9 tablas. **Parte** y **Fuente** no son tablas (D2). Evaluación guarda el evaluador como texto (D6). Evidencia sin descripción (D4) | Parcial |
| 4 | Claves foráneas, unicidad y transacciones | `PRAGMA foreign_keys = ON`. `UNIQUE (evaluation_id, item_id)`, `UNIQUE (checklist_version_id, code)` y `UNIQUE (part_code, version)`. Respuesta e historial, y versión con sus ítems, en `BEGIN IMMEDIATE … COMMIT` | Conforme |
| 5 | Matriz de permisos por rol; usuario desactivado pierde acceso; el administrador no puede quitarse su rol | Implementado y probado (F3, `user_api_test.dart`, `auth_store_test.dart`) | Conforme |
| 6 | Pruebas de dominio, API e interfaz | 28 pruebas del servidor y 34 de la app, más F1–F12. Faltan las pruebas de interfaz manuales señaladas en la matriz | Parcial |
| 6 | Respaldo con el mecanismo de SQLite y **restauración probada** | El README indica copiar la base con el servicio detenido. No hay registro de una restauración | **Pendiente D9** |
| 6 | Instancia compartida por HTTPS para la revisión del docente | No realizada; solo hay instalación local y Docker Compose en `127.0.0.1` | **Pendiente D10** |
| 7 | Trazabilidad requisito → componente → evidencia | Entregada en `docs/trazabilidad.md` (PR #63) | Conforme |

## 2. Desviaciones y acciones

| ID | Desviación | Efecto | Acción propuesta | Responsable |
|---|---|---|---|---|
| D1 | Evidencias como BLOB en SQLite en lugar de un directorio privado | Positivo para el respaldo (un solo archivo) y la seguridad (no se sirven como archivos). La base crece con los adjuntos | Aceptar y **actualizar §2 y §4** del diseño | Alexander |
| D2 | Partes y fichas como JSON de la app, no en la base | Un administrador no puede crear ni corregir una ficha sin recompilar; una norma creada en M7 aparece para evaluar, pero no en la biblioteca | Decidir: aceptarlo y actualizar §1 y §4, o pasar las fichas a la base | Alexander, con decisión del equipo |
| D3 | La versión vigente de una lista es la de mayor `id`, sin aprobación | Las evaluaciones usan listas preliminares (RF-06 no cumple) | Vigente = última **revisada**, y acción de administrador para aprobar una versión con revisor y fecha | Alexander |
| D4 | Evidencia sin descripción ni borrado, un solo enlace | RF-08 parcial | Añadir `description` a `answer_attachments`, ruta de borrado mientras la evaluación está en curso y varios enlaces | Alexander |
| D5 | Sin auditoría de administración | No se puede demostrar quién cambió un rol o creó una versión de lista | Tabla de eventos de administración (autor, fecha, acción, antes/después), o al menos `created_by` y `created_at` en `checklist_versions` | Alexander |
| D6 | Evaluador y autor guardados como nombre visible | Si se renombra una cuenta, se pierde el vínculo verificable | Guardar el `id` del usuario y mostrar el nombre al consultar | Alexander |
| D7 | Biblioteca pública | Contradice DP-01, RNF-03 y el diseño | Decisión registrada del CL; si se acepta, Ariel actualiza `requisitos.md` y Alexander §3.1 | Jerson y equipo |
| D8 | Reporte CSV | RF-13 no cumple y el CSV no se abre en columnas con Excel es-EC | Exportar XLSX o PDF, o al menos CSV con `;` y decimales con coma | Alexander |
| D9 | Restauración no probada | No se puede afirmar que el respaldo sirve | Copiar `datos.sqlite`, restaurarlo en otra carpeta y comprobar evaluaciones y adjuntos; registrarlo | Alexander o Ariel |
| D10 | Sin instancia compartida | CA-RNF02.2 y el entregable 2 (acceso del docente) pendientes | Definir si basta la instalación local con instrucciones o si se despliega | Equipo |

## 3. Conclusión

La arquitectura implementada sigue el diseño en lo esencial:

- tres capas, con el cálculo y los permisos solo en el servidor;
- el almacenamiento SQLite con integridad referencial, unicidad y transacciones;
- el modelo de seguridad;
- la versión fija de lista por evaluación y la inmutabilidad tras finalizar.

El diseño **está desactualizado** en tres puntos aceptables, que solo requieren actualizar el documento: evidencias en SQLite (D1), fichas como recursos de la app (D2, si el equipo lo acepta) y la parte de DP-01 que decida el CL (D7).

Hay **cuatro desviaciones que requieren cambios de código** para cumplir requisitos ya validados: versión vigente de las listas (D3), evidencias (D4), auditoría (D5) y formato del reporte (D8). Son las mismas que la matriz de trazabilidad marca como bloqueantes para RF-06, RF-08, RF-13 y RF-15.

**Decisión de esta revisión:** el diseño se aprueba con observaciones. Se cierra cuando:

- `docs/diseno_software.md` refleje D1, D2 y D7 según lo decidido;
- D3, D4, D5 y D8 tengan su corrección o una decisión del equipo registrada.

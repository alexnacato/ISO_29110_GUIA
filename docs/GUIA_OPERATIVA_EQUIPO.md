# Guía operativa del equipo: ISO-Guía 29110

**Estado:** plan de ejecución y lista de verificación; no acredita trabajo todavía no realizado. **Actualizado:** 30 de noviembre de 2026.  
**Base:** `Guia_Proyecto_Final_ISO-29110.md`, `Guia_Actividad_ISO_29110_ESPE.pdf` y [ROADMAP.md](ROADMAP.md). Los dos primeros archivos se conservan fuera del repositorio.  
**Equipo previsto:** Alexander Ñacato, Leidy Saraguro, Jerson Llumiquinga y Ariel Llumiquinga.  
**Tiempo:** D1–D14 son jornadas de trabajo relativas. Leidy debe registrar fechas reales, horas y fecha límite de Moodle antes de convertirlas en calendario.

## 1. Decisiones que deben resolverse al inicio

1. **Número de integrantes:** la guía de la actividad indica «grupal, de 3 estudiantes», pero este proyecto se ha planificado para cuatro. Leidy debe consultar al docente y guardar la respuesta real antes de presentar la composición del equipo como aprobada. Mientras tanto, las tareas de este documento están repartidas entre cuatro.
2. **Fecha de entrega:** la fuente remite a Moodle y no fija aquí una fecha. Leidy registra la fecha y la compara con D1–D14. La Tabla 8 de la guía también menciona tres semanas, aunque el encabezado habla de dos: manda la fecha oficial comunicada por el docente.
3. **Acceso a las normas:** Ariel y los autores de contenido verifican edición, enlace, tipo de acceso y fecha de consulta de las **14 partes individuales**. Si falta acceso autorizado, se documenta el bloqueo y se consulta al docente o biblioteca. Nadie inventa apartados ni distribuye PDF de pago.
4. **Persistencia y seguridad:** Alexander y Ariel eligen y documentan la solución antes de M4/M7. Flutter Web por sí solo no protege usuarios ni contenido: las contraseñas deben guardarse con hash y los permisos deben comprobarse en el servicio de datos, además de la interfaz. El contenido agregado en M7 debe persistir y aparecer sin recompilar.
5. **Casos de cálculo que la guía no define por completo:** Ariel propone y Jerson valida qué mostrar para 0 % con respuestas `NC`, todos los ítems `NA`, ítems sin responder y evidencias ausentes. Registrar la decisión en requisitos antes de implementar el tablero. La fórmula exigida permanece `((C + 0,5 × P) / (T − NA)) × 100`.

## 2. Estado inicial comprobado y regla de verdad

- `main` contiene el README inicial; `chore/flutter-web-scaffold` contiene un esqueleto Flutter Web pendiente de integrar por PR.
- `docs/project-roadmap` contiene el commit `a3a7d8b` del cronograma. Al revisar esta guía, el archivo y el libro Kanban están todavía **sin seguimiento Git** en esa rama; se deben revisar, añadir, confirmar y subir antes de abrir o actualizar su PR. No están en `main` por el solo hecho de existir en la carpeta local.
- El libro [Kanban_ISO29110.xlsm](gestion/Kanban_ISO29110.xlsm) sirve para coordinar tareas; **no sustituye** el sistema web, los commits, las pruebas ni las evidencias GP/IS.
- Cada commit de las tablas siguientes es una **unidad de trabajo prevista**, con un mensaje sugerido. Solo se crea cuando los archivos descritos existen y el trabajo se realizó. Nadie simula autores, revisiones, aprobaciones, resultados de pruebas, fechas o aceptación.
- Si cambia la solución técnica o el orden, Leidy registra el cambio y se actualiza esta guía. Un PR pequeño y real vale más que acumular commits vacíos para completar una cifra.

## 3. Flujo Git obligatorio para todos

1. Cada integrante usa **su cuenta GitHub y su configuración Git personal**. Leidy verifica acceso al repositorio. Nadie hace commits en nombre de otro.
2. Antes de cada rama: `git switch main`, `git pull --ff-only origin main`, `git switch -c <rama>`. Si ya existe, actualizarla con `main` después de coordinar con su autor; no trabajar sobre una base vieja sin revisar conflictos.
3. Por cada unidad terminada: `git status`, revisar `git diff`, añadir solo archivos propios, `git commit -m "<mensaje de la tabla>"`, `git push -u origin <rama>` la primera vez y luego `git push`.
4. Abrir PR hacia `main` con: objetivo, rúbrica/RF/RNF cubiertos, archivos cambiados, prueba ejecutada y resultado real, capturas o enlaces cuando correspondan, limitaciones y revisor. El revisor debe ser otra persona; registra observaciones y el autor las corrige en la misma rama.
5. Integrar con **Merge pull request** para conservar los commits individuales. No usar Squash para las PR de esta guía. El esqueleto Flutter puede integrarlo Alexander tras revisarlo; las demás PR requieren revisión de otra persona. Comprobar el resultado en `main` antes de marcar la tarea como hecha.
6. No guardar contraseñas, tokens, PDF ISO de pago, datos personales reales ni archivos temporales en Git. El usuario de prueba se entrega por canal privado. Los documentos finales editables se versionan; PDF/ZIP finales se generan y revisan después.

**Orden de integración:** `chore/flutter-web-scaffold` y `docs/project-roadmap` → `docs/project-plan` y `docs/requirements` → `docs/client-validation` → `docs/software-design` y fuentes/catálogo → `feat/catalog` → `feat/evaluations` → `feat/dashboard` → `feat/reports` y `feat/admin` → pruebas finales, manuales y entrega. Algunas ramas de documentación pueden avanzar en paralelo si no pisan los mismos archivos.

### 3.1 Primera vez en GitHub: cuenta, invitación y copia local

1. Cada persona crea o abre **su propia cuenta** de GitHub, comunica su usuario a Leidy y acepta la invitación al repositorio desde GitHub o el correo. Leidy confirma que las cuatro cuentas tienen acceso de escritura. Si alguien no puede abrir el repositorio, debe resolver el acceso antes de intentar subir cambios.
2. Instalar Git y comprobarlo en PowerShell con `git --version`. Instalar Flutter solo a quien vaya a ejecutar o revisar la aplicación. En GitHub, la opción **Code → HTTPS** muestra la dirección para clonar. La dirección de este equipo es `https://github.com/alexnacato/ISO_29110_GUIA.git`.
3. Cada integrante clona en **una carpeta nueva propia**, no dentro de otra copia Git del proyecto. Desde la carpeta donde quiere guardar el trabajo ejecuta:

   ```powershell
   git clone https://github.com/alexnacato/ISO_29110_GUIA.git
   cd ISO_29110_GUIA
   git remote -v
   git status
   ```

4. Configurar identidad **en ese clon** con el nombre y el correo que cada persona tenga verificado en GitHub (o su dirección privada `noreply` de GitHub). Sustituir ambos valores; no copiar la identidad del ejemplo:

   ```powershell
   git config user.name "NOMBRE REAL DEL INTEGRANTE"
   git config user.email "CORREO VERIFICADO EN GITHUB"
   git config --get user.name
   git config --get user.email
   ```

5. Para el primer `push`, GitHub solicitará autenticación mediante navegador, gestor de credenciales o token. **La contraseña normal de GitHub no se escribe como contraseña de Git en HTTPS.** Nadie comparte credenciales ni usa la sesión de otro integrante. La identidad de `git config` indica autor del commit; la autenticación de GitHub autoriza el envío: se necesitan ambas.

**Importante para este repositorio:** la carpeta antigua `Proyecto2paricalAseguramiento` es material de referencia y tiene otro Git local sin commits. Los aportes de esta guía van al clon de `ISO_29110_GUIA`, cuyo remoto figura arriba. Si se reutiliza un archivo del prototipo anterior, el autor lo revisa, adapta y prueba en una rama de este repositorio antes de confirmarlo.

**Primera integración del equipo:** Alexander comprueba `git status` en `docs/project-roadmap`, revisa el cambio del README y el contenido del `.xlsm`, añade expresamente `docs/GUIA_OPERATIVA_EQUIPO.md` y `docs/gestion/Kanban_ISO29110.xlsm`, confirma solo su revisión y sube la rama con `git push -u origin docs/project-roadmap`. Si incorpora los scripts de generación, los revisa y los añade por separado; el libro ya creado no necesita volver a generarse para usarlo. Abre la PR de esa rama hacia `main`. Verifica también si ya existe una PR de `chore/flutter-web-scaffold`; si no existe, la abre desde esa rama remota. Ambas integraciones se comprueban en `main` antes de que los demás creen ramas que dependan de ellas.

### 3.2 Un ciclo completo de trabajo, desde la tarea hasta `main`

Ejemplo de **Ariel** con requisitos; Leidy, Jerson y Alexander sustituyen rama, archivos y mensaje por los de sus tablas. Abrir una rama nueva para cada tarea revisable y no crearla hasta haber actualizado `main`.

```powershell
git switch main
git pull --ff-only origin main
git switch -c docs/requirements
# Ahora editar docs/requisitos.md y docs/trazabilidad.md.
git status
git diff
git add docs/requisitos.md docs/trazabilidad.md
git diff --cached
git commit -m "docs(requirements): specify functional acceptance criteria"
git push -u origin docs/requirements
```

`git add` selecciona los archivos; `git commit` guarda el cambio en la rama **local**; `git push` lo publica en GitHub. El mensaje del commit se escribe solo después de que el resultado exista. Para posteriores commits de la misma rama, usar `git add RUTA`, `git commit -m "MENSAJE"` y `git push`. Si `git status` muestra archivos ajenos a la tarea, no incluirlos. Si muestra `nothing to commit`, primero hay que realizar un cambio real; no crear commits vacíos.

En GitHub, abrir el repositorio → **Pull requests → New pull request** (o el botón **Compare & pull request** tras subir la rama). Elegir **base: `main`** y **compare: `docs/requirements`**. Antes de pulsar **Create pull request**, mirar **Files changed**: deben aparecer solo los archivos previstos. Escribir título, tarea/criterios RF o GP/IS, qué cambió, prueba o revisión ejecutada con resultado real, evidencia o captura, limitaciones y revisor. Si el trabajo aún no está listo, crear **Draft pull request** y pasarlo a revisión cuando esté completo. [Pasos oficiales para crear una PR](https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request).

Otra persona revisa **Files changed**, comprueba la evidencia y deja comentario o aprobación. El autor corrige en **la misma rama**, hace otro commit y `git push`; la PR se actualiza sola. Si Jerson valida los requisitos como CL, deja su decisión real en el registro de IS.2; una aprobación técnica de PR no reemplaza esa validación. Una vez aprobada y con comprobaciones satisfactorias, la persona que coordina la integración usa **Merge pull request → Confirm merge**. Comprobar que los archivos aparecen en `main` y enlazar la PR en el Kanban. Para conservar los commits personales, no elegir **Squash and merge**; tampoco cambiar a **Rebase and merge** sin acuerdo del equipo. [Métodos de integración de GitHub](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/about-merge-methods-on-github).

Después de integrar, cada persona ejecuta `git switch main` y `git pull --ff-only origin main` **antes de crear la siguiente rama**. Puede borrar su rama temporal después de verificar que está integrada; nunca borrar una rama con trabajo sin integrar. No hacer `git push origin main` desde un clon personal para saltarse la revisión.

### 3.3 Si aparecen problemas frecuentes

| Mensaje o situación | Acción segura |
|---|---|
| `Permission denied` o acceso 403 al subir | Confirmar invitación aceptada, cuenta autenticada y permiso de escritura; Leidy revisa acceso. No usar la cuenta de Alexander. |
| `fatal: not a git repository` | Abrir PowerShell dentro de la carpeta clonada `ISO_29110_GUIA`, no en `app/` del proyecto antiguo ni en una carpeta cualquiera. |
| `Author identity unknown` | Configurar `user.name` y `user.email` reales en ese clon antes de volver a confirmar. |
| `git pull --ff-only` no puede avanzar | Detenerse y revisar `git status` y la rama actual. Si hay cambios propios sin confirmar, terminarlos en su rama; no sobrescribir ni resetear trabajo. Coordinar con Ariel o Alexander si hubo una divergencia. |
| GitHub marca **This branch has conflicts** | El autor avisa al revisor; actualiza `main`, integra esos cambios en su rama, resuelve cada archivo, comprueba el resultado, confirma la resolución y sube la misma rama. El conflicto se decide leyendo ambas versiones; no aceptar automáticamente una completa. [Guía oficial de conflictos](https://docs.github.com/en/pull-requests/reference/merge-conflicts). |
| La PR muestra archivos o commits inesperados | Confirmar que la base es `main`, que se creó la rama desde `main` actualizado y que no se agregaron archivos ajenos. Pedir revisión antes de integrar. |

### 3.4 Usar el Kanban que ya existe

El libro está en [Kanban_ISO29110.xlsm](gestion/Kanban_ISO29110.xlsm). Tiene las hojas **Tablero**, **Tareas**, **Guia** y **Configuracion**. La hoja **Tareas** contiene `ID`, `Tarea`, `Hito`, `Responsable`, `Estado`, `Prioridad`, `Inicio`, `Vencimiento`, `Avance %`, `Días restantes`, `Alerta` y `Notas`. El equipo edita las columnas de datos de la tarea y deja que las fórmulas calculen días y alerta. La hoja **Tablero** sirve para mirar el progreso; la decisión y la evidencia siguen en los documentos y PR.

1. Leidy crea o identifica una fila por resultado revisable, con ID único, responsable, jornada D1–D14, prioridad y fecha real cuando se confirme el plazo. En **Notas** escribe el RF/RNF o GP/IS, la rama prevista, el criterio de terminado y, al avanzar, enlaces a PR, commit, prueba o documento. Si una fila cubre más de un resultado independiente, dividirla para poder revisar cada uno.
2. Usar exactamente estos estados de **Configuracion**: **Por hacer** cuando aún no inicia; **En curso** mientras se produce; **En revisión** cuando hay PR o evidencia esperando a otro integrante; **Bloqueada** cuando falta acceso, decisión o dependencia, con causa y responsable de desbloqueo en Notas; **Hecha** solo cuando el resultado se comprobó y, si corresponde, la PR quedó integrada en `main`. El porcentaje de avance no reemplaza esa condición.
3. Al inicio de cada jornada, cada responsable toma sus filas y Leidy revisa dependencias; al cierre, añade enlace y resultado real, y actualiza estado. Si una tarea se retrasa, registra la causa, la acción y la fecha ajustada en el plan GP.2/GP.3. El Kanban coordina el trabajo, pero una casilla **Hecha** no demuestra una prueba o aceptación que no se haya ejecutado.
4. Como el archivo es un `.xlsm` compartido, Leidy coordina quién lo edita y publica una versión revisada; los demás comunican sus cambios o trabajan sobre filas distintas con una estrategia acordada para evitar sobrescribir el libro. Los scripts de `scripts/` son para construir o comprobar el tablero; **no** se ejecutan como parte del flujo diario de mover tareas.

**Cobertura pendiente del tablero:** el libro contiene **17 tarjetas iniciales (TK-001–TK-017)**. Son un resumen y todavía no separan todos los resultados exigidos por las tablas de este guion. Antes de usarlo como control de la rúbrica, Leidy crea las siguientes tarjetas o comprueba que ya existan con otro ID. Los IDs siguientes son **propuestos**, no registros ya creados; al añadirlos se conserva la numeración única del libro. Cada tarjeta recibe enlace a su PR/evidencia en **Notas** y pasa a **Hecha** solo tras comprobar su condición de cierre.

| ID propuesto | Resultado que falta controlar por separado | Responsable | Hito |
|---|---|---|---|
| TK-018 | Integrar esta guía y el Kanban mediante PR; verificar también la PR del esqueleto Flutter | Alexander | D1 |
| TK-019 | Confirmar con el docente el equipo de cuatro y registrar fecha oficial de Moodle | Leidy | D1–D2 |
| TK-020 | Enunciado, plan, acta inicial real y revisión del plan IS.1 | Leidy | D2 |
| TK-021 | Cuatro fichas/listas de Leidy, con fuentes y revisión de Ariel | Leidy | D5–D7 |
| TK-022 | Cuatro fichas/listas de Jerson, con fuentes y revisión de Ariel | Jerson | D5–D7 |
| TK-023 | Seis fichas/listas de Ariel y cobertura de tareas GP/IS en 5-1-2 | Ariel | D5–D7 |
| TK-024 | Cargar y probar las 14 listas con ítems únicos y evidencias persistentes | Alexander | D8 |
| TK-025 | Crear gráficos, brechas NC/P y acciones de mejora del tablero M5 | Alexander | D10 |
| TK-026 | Implementar M7: usuarios, permisos efectivos y edición de contenido sin recompilar | Alexander | D12 |
| TK-027 | Probar RNF-01–RNF-07 y registrar versión, ambiente, esperado y observado | Jerson | D12–D13 |
| TK-028 | Desplegar o instalar en otro equipo y verificar acceso con usuario de prueba | Alexander | D12–D13 |
| TK-029 | Redactar y comprobar manual de usuario | Jerson | D13 |
| TK-030 | Redactar y reproducir manual técnico de instalación y mantenimiento | Alexander | D13 |
| TK-031 | Generar desde la app y cotejar el reporte de la evaluación de ejemplo | Alexander | D13 |
| TK-032 | Completar índice y paquete de evidencias GP.1–GP.4 e IS.1–IS.6 | Leidy | D13 |
| TK-033 | Ejecutar aceptación final y registrar decisión real del cliente interno | Jerson | D14 |
| TK-034 | Ensayar presentación de diez minutos con participación de los cuatro | Leidy | D14 |

Las tarjetas TK-002, TK-016 y TK-017 existentes siguen siendo útiles para coordinación y cierre; las nuevas permiten saber **qué producto concreto falta**. Si un ID ya se empleó al trabajar el libro, usar el siguiente libre y conservar la relación con esta tabla en Notas.

## 4. Reparto exacto de las 14 partes

El código completo es `29110-...`. La última fila de la Tabla 6 de la guía agrupa 5-6-1 y 5-6-2, pero **son dos partes y dos fichas**. Cada autor crea un archivo por código en `docs/catalogo/`, con ficha y borrador de lista; Alexander incorpora el contenido revisado al almacenamiento que use la app. Los nombres de archivo son una propuesta estable para evitar conflictos.

Para que todos entreguen el mismo formato, cada autor **copia** [PLANTILLA_PARTE_29110.md](catalogo/PLANTILLA_PARTE_29110.md) y la renombra con su código, por ejemplo `docs/catalogo/29110-3-1.md`. No editar la plantilla como si fuera una parte terminada. Cada archivo contiene ficha, fuentes, lista, estado de revisión y enlace a su PR; el commit lo hace quien realmente redactó esa parte.

| Autor | Partes y archivos propios |
|---|---|
| Leidy | `29110-1-1.md`, `29110-1-2.md`, `29110-2-1.md`, `29110-3-2.md` |
| Jerson | `29110-3-1.md`, `29110-5-3.md`, `29110-5-6-1.md`, `29110-5-6-2.md` |
| Ariel | `29110-4-1.md`, `29110-5-1-1.md`, `29110-5-1-2.md`, `29110-5-1-3.md`, `29110-5-1-4.md`, `29110-5-4.md` |

**Plantilla de aceptación de cada ficha:** código; título; edición comprobada; grupo; propósito; introducción original; audiencia; perfiles; contenido principal; partes relacionadas; enlace oficial o institucional autorizado; tipo de acceso (`gratuito`, `de pago` o `institucional`); fuente, URL y fecha de consulta; estado de revisión. La lista de esa parte contiene IDs únicos, apartado/proceso/actividad cuando corresponda, enunciado verificable, evidencia esperada, rol y fuente. **Cada parte distinta de 5-1-2 tiene al menos cinco ítems**; para 5-1-2 se cubren las tareas aplicables de GP e IS verificadas en la fuente autorizada, usando la Tabla 7 como punto de partida, no como lista completa. Ariel revisa fuentes y consistencia; Jerson verifica navegación y enlaces en la app.

### 4.1 Cómo preparar una ficha cuando el texto completo es de pago

**La «ficha» es un resumen original que escribe el equipo, no un PDF ya preparado por ISO ni una copia de la norma.** Para redactarla, cada autor abre la página oficial de su parte en el [catálogo ISO](https://www.iso.org/standards.html) y usa únicamente lo que puede consultar legítimamente: código, título, edición, estado, resumen público y vista previa disponible. Por ejemplo, la [Parte 3-1:2020](https://www.iso.org/standard/71951.html) muestra sus datos y resumen, aunque el documento completo sea de pago. La ficha puede enlazar esa página e indicar «de pago»; el botón M3 no necesita entregar el PDF.

1. Buscar el **código exacto** en ISO y comprobar la edición frente a la Tabla 6. Registrar URL, fecha de consulta y estado publicado o retirado. Si ISO anuncia una edición futura todavía «en publicación», distinguirla de la edición ya publicada; no presentarla como texto disponible.
2. Redactar con palabras propias la introducción, propósito, audiencia y relación con otras partes a partir del resumen público y de fuentes autorizadas. Indicar la fuente al lado de cada dato sustantivo. Usar «contenido principal según el resumen público» cuando no se pudo consultar el índice o las tareas completas.
3. Para una parte gratuita, obtener el documento desde la **misma página oficial** y confirmar que el archivo completo figura a costo cero. La [Parte 5-1-2:2025, Perfil Básico](https://www.iso.org/standard/82669.html) y la [Parte 5-1-1:2025, Perfil de Entrada](https://www.iso.org/standard/85420.html) aparecen a costo cero en ISO; la edición citada por la guía académica puede ser anterior. El acceso gratuito no autoriza a copiar todo su texto dentro de la app o de Git.
4. Para las partes de pago, Leidy consulta **biblioteca de ESPE, acceso institucional o docente** con una lista de códigos y ediciones; Ariel registra respuesta y alcance de la licencia. Si se obtiene acceso autorizado, el autor lee las tareas aplicables, redacta ítems propios con referencia a sección y evidencia esperada, y Ariel los revisa. No se sube el PDF ni se comparte la cuenta o archivo licenciado en GitHub.
5. Si no llega el acceso, se puede avanzar con **preguntas generales de preparación** sustentadas en el resumen público, identificadas como borrador. No afirmar que cubren «todas las tareas» ni que representan requisitos textuales de la norma sin haberlos comprobado. Marcar la lista «pendiente de validación de contenido» y consultar al docente si ese alcance es aceptable para la entrega. El número de cinco ítems por parte no justifica inventar cláusulas.

Formato mínimo de cada archivo `docs/catalogo/29110-...md` (la carpeta se crea en la rama de quien redacta):

```markdown
# ISO/IEC 29110-[código]:[edición comprobada]
- Fuente oficial y fecha de consulta:
- Estado y tipo de acceso: gratuito / de pago / institucional
- Texto completo consultado legalmente: sí / no; vía autorizada:
- Propósito, audiencia, perfiles y relación con otras partes (paráfrasis con fuente):
- Contenido que se pudo verificar:
- Límites de información y preguntas pendientes al docente:
## Lista de verificación (archivo de trabajo; no atribuir tareas no consultadas)
| ID único | Apartado o tema verificable | Pregunta propia | Evidencia esperada | Rol | Fuente/sección | Estado de revisión |
## Revisión
- Autor, revisor, fecha, correcciones y decisión real:
```

En el Kanban, una ficha pública completa puede pasar a **En revisión** aunque su lista siga bloqueada por falta de acceso. Separar ambas tareas si tienen estados distintos. El criterio M1–M3 se verifica por ficha, fuentes y enlace; **M4** necesita además las listas completas y revisadas. [ISO explica qué partes se pueden previsualizar y cómo se licencia el contenido](https://www.iso.org/contact-iso.html).

## 5. Secuencia de Alexander Ñacato — diseño, programación y despliegue

**Rol:** DIS/PR. **Revisor principal:** Ariel para diseño, código y seguridad; Jerson ejecuta pruebas de uso. Cada fila representa un commit sugerido después de completar su resultado.

| Orden / jornada | Rama | Commit sugerido | Archivos y resultado comprobable |
|---|---|---|---|
| A00 · D1 | `docs/project-roadmap` | `docs(plan): add team execution guide and task board` | Revisar y subir este archivo y `docs/gestion/Kanban_ISO29110.xlsm`; revisar los scripts por separado si se van a versionar. Son herramientas de coordinación, no evidencia de módulos terminados. El commit previo `a3a7d8b` del cronograma ya existe. |
| A01 · D1 | `chore/flutter-web-scaffold` | `chore(flutter): scaffold web application` | **Ya existe** `1f4ef8a`; abrir o terminar PR, confirmar que `flutter pub get`, análisis y arranque web funcionan en otra máquina. No crear un segundo commit con este mensaje sin cambios reales. |
| A02 · D2–D3 | `docs/software-design` | `docs(design): define architecture and user flows` | `docs/diseno_software.md`: capas de presentación, negocio y datos; flujos M1–M7; mapa de navegación y relación RF → componentes. Depende de requisitos validados. |
| A03 · D3–D4 | `docs/software-design` | `docs(design): specify persistence and access control` | En el mismo diseño: entidades de la Tabla 5, decisión de almacenamiento, autenticación, hash, permisos, evidencias, respaldo y forma de añadir normas sin recompilar; revisión de Ariel. |
| A04 · D4–D5 | `feat/catalog` | `feat(catalog): add extensible standard data model` | `app/lib/` y esquema/semillas de `app/assets/` o almacenamiento elegido: familia, parte, apartado, ítem, fuente, edición y acceso; prueba de carga y validación de IDs. |
| A05 · D5 | `feat/catalog` | `feat(catalog): build grouped index and search` | M1: grupos, índice, búsqueda por palabra y resultado que abre la ficha; casos de términos presentes/ausentes. |
| A06 · D5–D6 | `feat/catalog` | `feat(catalog): add navigable family map` | RF-03: mapa con navegación a cada ficha, texto alternativo o equivalente y uso por teclado. |
| A07 · D6 | `feat/catalog` | `feat(catalog): show standard details and access links` | M2/M3: campos completos de las 14 fichas revisadas, botón de consulta, tipo de acceso visible, enlaces externos seguros; no incrustar documentos protegidos. |
| A08 · D6 | `feat/catalog` | `test(catalog): cover standard loading and navigation` | `app/test/`: datos válidos/inválidos, 14 códigos únicos, búsqueda, ficha y navegación; anexar resultados reales al PR. |
| A09 · D7 | `feat/evaluations` | `feat(evaluation): persist organizations and sessions` | RF-05/RF-14: organización, tamaño, perfil, evaluación con fecha/evaluador, almacenamiento y reapertura; prueba de cerrar y volver a abrir. |
| A10 · D7–D8 | `feat/evaluations` | `feat(evaluation): record checklist answers and evidence` | M4: C/P/NC/NA, responsable, fecha, observación y archivo/enlace por ítem; validaciones de datos y permisos de edición. |
| A11 · D8 | `feat/evaluations` | `test(evaluation): cover persistence and answer history` | Pruebas de las cuatro respuestas, evidencia, actualización, historial y evaluación reabierta; cotejar con casos de Jerson. |
| A12 · D9 | `feat/dashboard` | `test(score): define denominator and boundary cases` | Pruebas de fórmula: C, P, NC, NA; 0 respuestas; todos NA; 0 % evaluado; 39/40, 79/80, 99/100; exigencia de evidencia para Conforme según decisión validada. |
| A13 · D9 | `feat/dashboard` | `feat(score): calculate compliance and application state` | Regla central M5 separada de la interfaz; agregados por norma, proceso y organización; sin división por cero ni porcentaje engañoso. |
| A14 · D10 | `feat/dashboard` | `feat(dashboard): show progress charts and gaps` | Gráficos legibles, filtros, brechas NC/P y acción de mejora; resultados iguales a evaluación guardada y cálculo manual de Jerson. |
| A15 · D11 | `feat/reports` | `feat(reports): export saved evaluation results` | M6: PDF o planilla generado desde una evaluación persistida, con norma, organización, porcentaje, estado, fecha, responsable y brechas; prueba de apertura y comparación con tablero. |
| A16 · D12 | `feat/admin` | `test(auth): define role permissions and denied actions` | Casos para administrador, evaluador y consultor: rutas/operaciones permitidas y denegadas. La prueba debe alcanzar el servicio de datos, no solo ocultar botones. |
| A17 · D12 | `feat/admin` | `feat(admin): manage users and standard content` | M7: login, roles, alta/edición/baja de normas, apartados, ítems y usuarios; nuevo contenido visible al consultar de nuevo sin recompilar. |
| A18 · D12 | `chore/deployment` | `chore(deploy): prepare reproducible web release` | Configuración de despliegue, variables documentadas sin secretos, usuario de prueba, URL o instalación; Ariel reproduce la instalación y Jerson inicia sesión. |
| A19 · D13 | `docs/technical-manual` | `docs(manual): explain installation and maintenance` | `docs/manuales/manual_tecnico.md`: requisitos, instalación, configuración, respaldo, restauración, arquitectura y solución de fallos; incluye versión probada. |
| A20 · D13–D14 | `fix/release-readiness` | `fix(release): resolve verified acceptance defects` | Solo defectos reales de IS.5, con ID, prueba de regresión y referencia al PR; análisis y pruebas vuelven a pasar. |
| A21 · D14 | `chore/release` | `chore(release): record deploy and version` | Versión identificada, `entrega/02_sistema.md`, URL o instalador, instrucciones de acceso y resultado de instalación reproducida; credenciales por canal privado. |

**Condición de cierre de Alexander:** M1–M7 funcionan en versión desplegada; pruebas automatizadas ejecutadas; README de instalación actualizado; arquitectura de tres capas y control de acceso comprobados; manual técnico y reporte de ejemplo pueden generarse desde la app. El cliente y el equipo revisan antes de marcar cerrado.

## 6. Secuencia de Leidy Saraguro — gestión y entrega

**Rol:** GP/ET. **Revisores:** Jerson para alcance y cambios, Ariel para fuentes, Alexander para reproducibilidad. Las actas y datos de avance se crean **después** de las reuniones y mediciones reales.

| Orden / jornada | Rama | Commit sugerido | Archivos y resultado comprobable |
|---|---|---|---|
| L01 · D1–D2 | `docs/project-plan` | `docs(scope): record reviewed work statement` | `docs/enunciado.md`: problema, alcance, entregables, criterios de aceptación y necesidades expresadas por Jerson; guardar su validación real o reservas. |
| L02 · D2 | `docs/project-plan` | `docs(plan): define team schedule and estimates` | `docs/plan_proyecto.md`: roles, disponibilidad confirmada, D1–D14 convertidos en fechas, tareas, horas, recursos y dependencias; comparar con fecha Moodle. |
| L03 · D2 | `docs/project-plan` | `docs(plan): add risks and version control strategy` | Riesgos de acceso a normas, seguridad, tiempo, cuatro integrantes y despliegue; responsables, respuesta y estrategia de ramas/PR. GP.1. |
| L04 · D1–D2 | `docs/project-plan` | `docs(gp): record kickoff and plan review` | `docs/evidencias/GP/` y `docs/evidencias/IS/`: acta inicial y revisión IS.1 con fecha, participantes, acuerdos y observaciones reales. |
| L05 · D3–D5 | `docs/catalog-foundations` | `docs(catalog): draft overview vocabulary and taxonomy` | Fichas/listas de 1-1, 1-2 y 2-1 en `docs/catalogo/`, con fuentes y fecha; mínimo cinco ítems verificables por parte. |
| L06 · D5–D6 | `docs/catalog-foundations` | `docs(catalog): draft certification scheme` | Ficha/lista de 3-2, incluida edición/enmienda a confirmar, acceso y al menos cinco ítems; Ariel revisa. |
| L07 · D4–D8 | `docs/progress-control` | `docs(gp): log meetings and actual progress` | GP.2: actas y avance plan/real con fechas, horas reales, bloqueos y enlaces a PR; evidencia de respaldo del repositorio. Repetir este tipo de commit por cada seguimiento real. |
| L08 · D8–D10 | `docs/progress-control` | `docs(gp): record changes and corrective actions` | GP.3: solicitud, impacto, decisión de Jerson, responsable y acción; no afirmar aprobación si está pendiente. Repetir por cada cambio real. |
| L09 · D10 | `docs/progress-control` | `docs(audit): check rubric coverage and open gaps` | Matriz de ocho criterios con estado real, prueba/enlace y faltantes; priorizar correcciones antes de M6/M7 y entrega. |
| L10 · D11–D13 | `docs/final-delivery` | `docs(report): integrate technical report sections` | `docs/informe/`: introducción, requisitos, arquitectura, modelo, tecnología, pruebas, referencias y declaración de uso de IA; aportes técnicos revisados por sus autores. |
| L11 · D13 | `docs/final-delivery` | `docs(delivery): assemble gp is evidence index` | Índice de GP.1–GP.4 e IS.1–IS.6 con enlaces, autor, fecha y versión; generar ZIP solo desde evidencias existentes. |
| L12 · D13–D14 | `docs/final-delivery` | `docs(delivery): prepare seven final artifacts` | `entrega/`: PDFs/ZIP finales revisados, enlace del repositorio, sistema, reporte generado y presentación; comprobar que cada archivo abre y corresponde a la versión. |
| L13 · D14 | `docs/final-delivery` | `docs(gp): record actual handoff and acceptance` | GP.4: configuración entregada y acta de aceptación, reservas o rechazo firmada/confirmada **solo tras** la demostración real; Jerson decide. |
| L14 · D14 | `docs/final-delivery` | `docs(presentation): record rehearsal and speaking plan` | Guion de 10 minutos, turnos de los cuatro, preguntas y ensayo con duración medida; registrar resultado real. |

**Condición de cierre de Leidy:** plan y avance coherentes; cambios rastreables; siete entregables revisados; historial Git de cuatro autores reales; informe APA 7 con Times New Roman 12, interlineado 1,5 y sangría 1,27 cm según la guía; declaración de IA y referencias completas. Confirmar con el docente la composición de cuatro integrantes.

## 7. Secuencia de Jerson Llumiquinga — cliente y pruebas

**Rol:** CL/ET. **Revisor de contenido:** Ariel. **Correcciones de software:** Alexander. Jerson valida como cliente; no debe darse por aceptado su trabajo antes de que lo confirme.

| Orden / jornada | Rama | Commit sugerido | Archivos y resultado comprobable |
|---|---|---|---|
| J01 · D1–D2 | `docs/client-validation` | `docs(client): define evaluation scenario and needs` | Escenario de organización/proyecto de ejemplo, necesidades y criterios de uso para M1–M7; revisión del enunciado. |
| J02 · D2 | `docs/client-validation` | `docs(client): record requirement validation` | `docs/evidencias/IS/validacion_requisitos.md`: requisitos aceptados, observados o rechazados, fecha y decisiones propias; Ariel ajusta RF/RNF. |
| J03 · D3–D5 | `docs/catalog-systems` | `docs(catalog): draft assessment and service parts` | Fichas/listas de 3-1 y 5-3, con enlaces, fuentes y mínimo cinco ítems por parte. |
| J04 · D5–D6 | `docs/catalog-systems` | `docs(catalog): draft systems entry and basic parts` | Fichas/listas separadas de 5-6-1 y 5-6-2, con mínimo cinco ítems por parte y revisión de Ariel. |
| J05 · D4–D6 | `test/catalog` | `test(catalog): define coverage and access cases` | Casos para 14 fichas, buscador, mapa, campos, citas, botón y tipo de acceso; tabla con resultado esperado, sin inventar resultado observado. |
| J06 · D6 | `test/catalog` | `test(catalog): record executed link and navigation checks` | IS.5: ejecutar sobre versión identificada, anotar 14 enlaces con fecha, acceso y resultado; defectos separados y comunicados a Alexander. |
| J07 · D7–D8 | `test/evaluation-flow` | `test(evaluation): define persistence and evidence cases` | Casos C/P/NC/NA, archivo/enlace, observación, responsable, fecha, historial, guardar/cerrar/reabrir y permisos. |
| J08 · D8 | `test/evaluation-flow` | `test(evaluation): record executed reopening results` | Resultados reales, capturas o referencias, defectos y repetición de casos corregidos; prueba RNF-02. |
| J09 · D9–D10 | `test/dashboard` | `test(score): compare manual and application results` | Cálculo manual firmado por sus datos de entrada; comparar norma/proceso/organización, estados de frontera, todos NA y sin respuestas. |
| J10 · D11–D12 | `test/reports-and-roles` | `test(release): verify report roles and usability` | Abrir reporte exportado y cotejar con datos; tres cuentas/roles, operaciones permitidas y prohibidas; medir RNF-01, RNF-04 y navegación por teclado. |
| J11 · D11–D13 | `docs/user-manual` | `docs(manual): document end user workflows` | `docs/manuales/manual_usuario.md`: iniciar sesión, buscar norma, evaluar, adjuntar evidencia, interpretar tablero, exportar y errores habituales; imágenes con texto alternativo. |
| J12 · D13 | `docs/acceptance` | `test(acceptance): execute release candidate scenarios` | IS.5: ejecutar los flujos completos en versión candidata y registrar esperado/observado, defectos, evidencia y repetición. |
| J13 · D13–D14 | `docs/acceptance` | `docs(client): record acceptance decision` | GP.4: acta real de aceptación, reservas o rechazo tras demostración; enlace a versión, criterios y defectos pendientes. |
| J14 · D14 | `docs/acceptance` | `docs(presentation): prepare client demo and questions` | Segmento propio de la demo, organización de ejemplo y preguntas/respuestas basadas en evidencia; ensayo cronometrado. |

**Condición de cierre de Jerson:** 14 fichas y enlaces revisados; flujo de evaluación reabierto; reporte, tablero y permisos comparados con datos reales; defectos reprobados tras corrección; aceptación registrada solo después de la demo.

## 8. Secuencia de Ariel Llumiquinga — análisis y revisión técnica

**Rol:** LT/AN. **Validación de requisitos:** Jerson. **Revisión de plan y fuentes:** Leidy; Alexander confirma viabilidad técnica.

| Orden / jornada | Rama | Commit sugerido | Archivos y resultado comprobable |
|---|---|---|---|
| R01 · D1–D2 | `docs/requirements` | `docs(requirements): specify functional acceptance criteria` | `docs/requisitos.md`: RF-01–RF-15 con actores, entradas, resultado verificable, prioridad y criterio de aceptación; distinguir M1–M5 indispensables y M6/M7 para máximo. |
| R02 · D2 | `docs/requirements` | `docs(requirements): specify nonfunctional checks` | RNF-01–RNF-07 con método de prueba: clics, reapertura, seguridad, tiempo <2 s en laboratorio, instalación ajena, contraste/teclado. |
| R03 · D2–D3 | `docs/requirements` | `docs(traceability): link requirements to design and tests` | `docs/trazabilidad.md`: RF/RNF → módulo/dato → caso de prueba → evidencia; registrar decisiones de 0 %, todos NA y evidencia para Conforme validadas por Jerson. |
| R04 · D3–D4 | `docs/catalog-sources` | `docs(catalog): register fourteen official sources` | `docs/catalogo/fuentes.md`: 14 códigos, edición verificada, URL, acceso, fecha de consulta, responsable y pendiente de autorización; sin afirmar acceso no comprobado. |
| R05 · D4 | `docs/catalog-sources` | `docs(review): verify catalog sources and editions` | Registro de revisión real de fuentes y borradores ajenos; contradicciones o bloqueos abiertos antes de aprobar fichas. |
| R06 · D4–D5 | `docs/catalog-profiles` | `docs(catalog): draft software profile specification` | Ficha/lista de 4-1, mínimo cinco ítems, relación entre perfiles y otras partes, cita y revisión. |
| R07 · D5–D6 | `docs/catalog-profiles` | `docs(catalog): draft entry and basic profile guides` | Fichas 5-1-1 y 5-1-2. Para 5-1-2, inventario de actividades/tareas GP e IS aplicables según fuente autorizada, con ítems únicos y evidencia esperada. |
| R08 · D5–D6 | `docs/catalog-profiles` | `docs(catalog): draft intermediate and advanced guides` | Fichas/listas de 5-1-3 y 5-1-4, mínimo cinco ítems por parte. |
| R09 · D5–D6 | `docs/catalog-profiles` | `docs(catalog): draft agile development guide` | Ficha/lista de 5-4, mínimo cinco ítems y edición/acceso verificados. |
| R10 · D4–D7 | `docs/design-review` | `docs(review): record architecture and data review` | IS.3: revisión fechada de capas, entidades de Tabla 5, formato extensible, seguridad, evidencia y trazabilidad; Alexander corrige observaciones. |
| R11 · D7–D8 | `docs/design-review` | `docs(review): verify fourteen checklist definitions` | 14 listas, IDs únicos, fuente por ítem, cobertura de 5-1-2, sin cláusulas inventadas; faltantes visibles. |
| R12 · D9–D10 | `test/calculation-review` | `test(score): review formula thresholds and gaps` | Revisión independiente del cálculo, estados, 0 respuestas, todos NA, agregados y brechas; registrar casos ejecutados y resultado real. |
| R13 · D10–D12 | `docs/technical-review` | `docs(review): check security and accessibility` | RNF-03 y RNF-07: permisos en capa de datos, hash, secretos fuera de Git, contraste, teclado, textos alternativos; comunicar defectos. |
| R14 · D12–D13 | `docs/technical-review` | `docs(review): reproduce installation and data changes` | RNF-06 y M7: instalar en otro equipo, iniciar sesión, crear nueva norma/ítem sin recompilar, verificar persistencia; registrar tiempo/resultado real. |
| R15 · D13–D14 | `docs/traceability-final` | `docs(traceability): close requirement evidence links` | Matriz final RF/RNF → versión → prueba → resultado → defecto/PR; revisar manual técnico, referencias e IS.6. |
| R16 · D14 | `docs/traceability-final` | `docs(presentation): prepare technical explanation` | Segmento propio de arquitectura, perfiles, cálculo y límites; ensayo con preguntas fundamentadas. |

**Condición de cierre de Ariel:** fuentes y 14 partes trazables; requisitos validados; diseño y seguridad revisados; cobertura de listas y fórmula verificada; matriz de trazabilidad sin requisitos sin prueba o sin estado explícito.

## 9. Puertas de salida por jornada

| Puerta | No se cierra hasta que exista… | Quién comprueba |
|---|---|---|
| D2 · alcance | Composición consultada al docente, fecha Moodle, enunciado, plan, RF/RNF revisados y validación real de Jerson. | Leidy, Jerson, Ariel |
| D4 · fuentes/diseño | 14 fuentes registradas con acceso y fecha; decisión de persistencia/autenticación; bloqueos de pago anotados. | Ariel y Alexander |
| D6 · M1–M3 | 14 fichas navegables con cita, búsqueda/mapa, botón y tipo de acceso; Jerson ejecutó casos y abrió defectos. | Jerson y Ariel |
| D8 · M4 | 14 listas; cinco ítems mínimos salvo 5-1-2, que cubre tareas aplicables; evaluación guardada y reabierta con C/P/NC/NA y evidencia. | Jerson y Ariel |
| D10 · M5 | Fórmula y estados probados, gráficos claros, brechas/acciones, comparación manual y casos de límite documentados. | Jerson y Ariel |
| D12 · M6/M7 | Reporte real generado, CRUD y tres roles verificados, nuevo contenido sin recompilar, versión candidata instalada en otro equipo. | Alexander, Jerson, Ariel |
| D14 · entrega | Siete entregables abiertos y cotejados, GP/IS completos y veraces, cuatro aportes Git, demo de diez minutos ensayada. | Leidy y todo el equipo |

Si una puerta falla, Leidy anota causa, impacto, responsable y nueva fecha; el equipo corrige y repite la prueba. No se convierte un borrador en resultado aprobado por cambiar una casilla del Kanban.

## 10. Matriz de cobertura de la rúbrica

| Criterio / peso | Evidencia para el nivel excelente | Construye | Verifica |
|---|---|---|---|
| M1–M2 · 20 % | 14 fichas completas, paráfrasis, citas, grupos, buscador y mapa navegable. | Autores de contenido + Alexander | Ariel (fuentes), Jerson (uso) |
| M3 · 10 % | 14 botones/enlaces funcionales y tipo de acceso visible; sin redistribución indebida. | Autores + Alexander | Jerson |
| M4 · 20 % | 14 listas revisadas; cuatro estados, archivo/enlace, fecha, responsable, observación e historial persistente. | Autores + Alexander | Ariel, Jerson |
| M5 · 15 % | Fórmula exacta, estados automáticos, gráficos, agregados y brechas, con pruebas de límites. | Alexander | Jerson, Ariel |
| M6–M7 · 10 % | Reporte exportado desde datos guardados; administración de contenido/usuarios con roles efectivos y alta sin recompilar. | Alexander | Jerson, Ariel |
| Calidad técnica · 10 % | Capas, pruebas, README, Git de cuatro autores; RNF-01–RNF-07 medidos. | Alexander + todo el equipo | Ariel, Jerson |
| GP/IS · 10 % | GP.1–GP.4 e IS.1–IS.6 fechados, coherentes y vinculados al trabajo real. | Leidy + responsables | Jerson, Ariel |
| Presentación · 5 % | Versión operativa y demo fluida de diez minutos; participan los cuatro y responden con evidencia. | Todo el equipo | Ensayo cruzado |

### Comprobaciones no funcionales que deben quedar registradas

| RNF | Prueba concreta | Responsable |
|---|---|
| RNF-01 | Desde la ficha, usuario nuevo marca un ítem en **menos de tres clics**; anotar pasos y observación. | Jerson |
| RNF-02 | Guardar, cerrar, volver a abrir y comprobar evaluación/evidencias. | Jerson |
| RNF-03 | Contraseña con hash; probar acciones denegadas por rol también contra el servicio de datos. | Ariel y Jerson |
| RNF-04 | Medir ficha y lista **<2 s** en equipo de laboratorio, con versión y condiciones registradas. | Jerson |
| RNF-05 | Ejecutar pruebas, comprobar README/instalación, estructura por capas y comentarios útiles. | Alexander y Ariel |
| RNF-06 | Seguir manual en otro equipo y registrar pasos, fallos y resultado. | Ariel |
| RNF-07 | Revisar contraste, textos alternativos y navegación básica por teclado. | Ariel y Jerson |

### Comprobación de RF-01–RF-15

| RF | Función que debe existir | Rama principal | Prueba de aceptación |
|---|---|---|---|
| RF-01 | Listar partes por grupo de documento. | `feat/catalog` | Jerson recorre los grupos y cuenta 14 partes individuales. |
| RF-02 | Introducción original y fuente en cada ficha. | `docs/catalog-*` + `feat/catalog` | Ariel revisa 14 paráfrasis y citas; Jerson las ve en la app. |
| RF-03 | Mapa gráfico navegable. | `feat/catalog` | Abrir una ficha desde cada nodo, con teclado. |
| RF-04 | Botón de consulta o descarga autorizada. | `feat/catalog` | Jerson prueba 14 botones y registra URL, fecha y tipo de acceso. |
| RF-05 | Crear organización/proyecto con tamaño y perfil. | `feat/evaluations` | Guardar y recuperar organización de ejemplo. |
| RF-06 | Lista de cada parte por proceso/actividad/tarea cuando aplique. | `feat/evaluations` | Ariel coteja 14 listas e IDs; Jerson navega sus grupos. |
| RF-07 | Respuestas C, P, NC y NA. | `feat/evaluations` | Probar y reabrir cada valor en cuatro ítems. |
| RF-08 | Archivo/enlace, observación, responsable y fecha. | `feat/evaluations` | Guardar, abrir y comprobar cada campo y evidencia. |
| RF-09 | Porcentaje por norma, proceso y organización. | `feat/dashboard` | Comparar con cálculo manual de datos conocidos. |
| RF-10 | Estado automático de Tabla 4. | `feat/dashboard` | Probar fronteras, sin respuestas y todos NA según decisión validada. |
| RF-11 | Indicadores y gráficos. | `feat/dashboard` | Verificar legibilidad y concordancia con respuestas guardadas. |
| RF-12 | Brechas NC/P con acción de mejora. | `feat/dashboard` | Comprobar que ambas respuestas aparecen y pueden seguirse. |
| RF-13 | Reporte PDF o planilla. | `feat/reports` | Abrir archivo exportado y cotejar con tablero. |
| RF-14 | Historial de evaluaciones. | `feat/evaluations` | Crear dos evaluaciones, cerrar/reabrir y comparar fechas/resultados. |
| RF-15 | CRUD de normas/apartados/ítems/usuarios por rol. | `feat/admin` | Tres cuentas: operaciones permitidas/denegadas y contenido nuevo sin recompilar. |

## 11. Evidencias ISO/IEC 29110: producto, autor y momento

| Actividad | Evidencia real exigida | Autor principal | Cuándo se registra |
|---|---|---|---|
| GP.1 | Enunciado revisado, plan con tareas/estimaciones/calendario/recursos/riesgos y estrategia Git. | Leidy; Jerson valida | D1–D2, tras la reunión |
| GP.2 | Actas, avance y respaldo periódico del repositorio. | Leidy | Cada seguimiento real |
| GP.3 | Comparación plan/real, acciones correctivas y solicitudes de cambio con decisión del CL. | Leidy; Jerson decide | Cuando haya desviación/cambio |
| GP.4 | Configuración entregada y acta de aceptación, reserva o rechazo. | Leidy y Jerson | Después de la demo final |
| IS.1 | Revisión del plan antes de implementar. | Ariel y equipo | D2 |
| IS.2 | Requisitos verificados y validación del cliente. | Ariel y Jerson | D2–D3 |
| IS.3 | Diseño y trazabilidad revisados. | Alexander y Ariel | D3–D4 |
| IS.4 | Código, pruebas unitarias y resultados ejecutados. | Alexander | Cada PR de implementación |
| IS.5 | Casos, procedimientos, resultados, defectos y repeticiones de integración. | Jerson, con Alexander | D6–D14 según versión |
| IS.6 | Versión identificada, manuales y mantenimiento. | Alexander, Ariel y Leidy | D13–D14 |

Formato mínimo por registro: fecha real, versión/commit, autor y participantes reales, requisito o tarea, procedimiento, esperado, observado, evidencia, defecto si existe y decisión. Una firma o aprobación solo la añade quien realmente la emitió.

## 12. Siete entregables finales y control de calidad

| N.º | Qué entregar | Preparación y comprobación final |
|---:|---|---|
| 1 | Enlace al código completo en GitHub. | Leidy comprueba `main`, README, PR y commits de los cuatro con cambios propios; Alexander confirma que la versión corresponde al despliegue. |
| 2 | Sistema web instalado o desplegado con usuario de prueba. | Alexander documenta URL o instalación en `entrega/02_sistema.md`; Ariel reproduce, Jerson entra; contraseña por canal privado. |
| 3 | Informe técnico APA 7 en PDF. | Leidy integra fuentes editables de `docs/informe/`; incluir introducción, RF/RNF, arquitectura, datos, tecnología, pruebas, referencias y declaración de IA; abrir PDF y revisar formato. |
| 4 | Carpeta o ZIP de GP/IS. | Leidy empaqueta evidencias reales de `docs/evidencias/`, con índice y coherencia de fechas/versiones; Jerson/Ariel comprueban. |
| 5 | Manual de usuario y manual técnico en PDF. | Jerson y Alexander redactan; Ariel comprueba instalación y exactitud; Leidy genera PDFs y prueba enlaces/capturas. |
| 6 | Reporte de evaluación de ejemplo generado por el sistema. | Alexander lo exporta desde datos guardados; Jerson coteja norma, respuestas, porcentaje, estado, fecha y responsable con el tablero. |
| 7 | Presentación y demostración de 10 minutos. | Los cuatro participan; Leidy cronometra ensayo, Jerson prepara escenario, Alexander ejecuta flujo, Ariel explica criterios y fuentes. |

**Lista final de bloqueo:** no entregar si faltan fichas o listas, hay enlaces rotos, hay PDFs protegidos copiados, el cálculo no coincide, las evaluaciones no persisten, los roles solo se ocultan en pantalla, el reporte no proviene del sistema, faltan evidencias GP/IS o se afirma una aceptación que no ocurrió. El equipo registra explícitamente cualquier pendiente y lo resuelve antes del cierre.

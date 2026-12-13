# Prueba de instalación en un segundo equipo (RNF-06)

| Campo | Registro |
|---|---|
| Responsable | Ariel Llumiquinga (LT/AN) |
| Fecha | 13 de diciembre de 2026 |
| Versión probada | PR #60, rama `feat/listas-evidencias-admin`, commit `ce39d20` |
| Equipo | Equipo personal de Ariel, distinto del equipo de desarrollo de Alexander. Windows 11 Home |
| Herramientas | Flutter 3.47.9 (Dart 3.13.7), Git; Docker 29.1.3 instalado pero no usado en esta prueba |
| Modo de instalación | Local sin Docker, según `server/README.md`: servicio Dart que sirve la compilación web en el mismo origen |
| Requisitos relacionados | RNF-06 (portabilidad), RNF-02 (persistencia), RNF-03 (acceso con sesión) |

## 1. Instalación

| Paso | Comando o acción | Esperado | Observado | Resultado |
|---|---|---|---|---|
| 1 | `git fetch origin` y `git switch feat/listas-evidencias-admin` | Copia local en `ce39d20` | `HEAD` en `ce39d20`, sin cambios locales | Pasa |
| 2 | Desde `app/`: `flutter pub get` y `flutter build web` | Compilación en `app/build/web` | `index.html` generado a las 12:53 | Pasa |
| 3 | Desde `server/`: `dart pub get` | Dependencias resueltas | Sin errores | Pasa |
| 4 | `dart run bin/init_admin.dart .\datos.sqlite ariel "Ariel Llumiquinga"` | Base creada con un administrador; contraseña pedida sin mostrarse | `datos.sqlite` creado a las 12:55 con el usuario `ariel`, rol administrador, activo | Pasa |
| 5 | `dart run bin/serve.dart .\datos.sqlite ..\app\build\web` en el puerto por defecto 8080 | Servicio en `http://127.0.0.1:8080` | El puerto 8080 ya estaba ocupado por el servicio de Windows `Apache24` (AppServ 9.3.0, Apache 2.4.41, inicio automático). `http://127.0.0.1:8080` muestra la página de AppServ, no la app | **Incidencia 1** |
| 6 | Arranque en otro puerto: `$env:ISO29110_PORT = "8081"` y el comando del paso 5 | Servicio en `http://127.0.0.1:8081` | El servicio escucha solo en `127.0.0.1:8081` y sirve la app | Pasa |
| 7 | Carga inicial de listas al arrancar | Listas instaladas sin intervención | 28 versiones de lista registradas: 14 de las fichas y 14 preliminares del 12 de diciembre | Pasa, con la observación de la PR #60 sobre la versión vigente |
| 8 | Inicio de sesión del administrador en el navegador | Acceso con el usuario creado | Primeros intentos sin éxito (0 sesiones registradas a las 13:13). A las 13:16 el inicio de sesión funcionó con la misma base y el mismo usuario | **Incidencia 2**, resuelta |

### Incidencias

1. **Puerto 8080 ocupado por otro servidor web.** Un equipo con AppServ, XAMPP u otro Apache instalado ya usa el 8080. Al repetir el arranque en ese puerto, el servicio termina con una excepción no controlada: `SocketException: Failed to create server socket (OS Error: Intento de acceso a un socket no permitido por sus permisos de acceso, errno = 10013)` y su traza. El mensaje habla de permisos y no dice que el puerto está ocupado; mientras tanto, `http://127.0.0.1:8080` sigue respondiendo con la página de Apache. **Solución aplicada:** `ISO29110_PORT=8081`. **Propuestas:** que `serve.dart` capture el error y muestre «El puerto 8080 está en uso; use ISO29110_PORT para elegir otro», y añadir al manual técnico y a `server/README.md` cómo comprobar el puerto (`netstat -ano | findstr :8080`) y cómo cambiarlo.
2. **Inicio de sesión fallido al principio.** La base no se recreó: el usuario y la contraseña del paso 4 funcionaron después. La causa más probable es que el navegador estaba en el puerto 8080 (Apache) y no en el 8081. No se determinó con certeza. Una comprobación independiente con una base temporal y un usuario de prueba en el puerto 8095 confirmó que `POST /api/login` responde 200 con cookie `HttpOnly; SameSite=Strict` y que la pantalla queda en «Sesión activa».

## 2. Pruebas funcionales sobre la instalación

Ejecutadas el 13 de diciembre de 2026, entre las 13:24 y las 13:45, contra `http://127.0.0.1:8081`, con la base del paso 4. Se usaron tres vías y se indica cuál en cada caso:

- **UI:** la pantalla de la app en el navegador, con la sesión del administrador `ariel`.
- **API (navegador):** llamadas `fetch` a las mismas rutas que usa la app, desde esa sesión y con su token CSRF. Se usaron para el selector de archivos, que no se puede manejar desde la automatización, y para comprobar valores exactos.
- **API (terminal):** `curl` con sesiones propias de las cuentas de prueba, para no cerrar la sesión del administrador.

Datos creados: la organización «Organización de prueba Ariel» (30 personas, perfil Básico), las cuentas `evaluador.prueba` y `consultor.prueba` (contraseñas generadas, fuera del repositorio) y cuatro evaluaciones (1: 29110-1-1, 2: 29110-1-2, 3: 29110-2-1, 4: 29110-3-2).

| # | Caso | Requisito | Vía | Esperado | Observado | Resultado |
|---|---|---|---|---|---|---|
| F1 | Biblioteca sin sesión | RF-01–RF-04, RF-16, DP-01 | API (terminal) y UI | DP-01: todo exige sesión | Sin cookie: `/`, `catalog.json` y las fichas responden 200, y el catálogo se muestra antes de iniciar sesión. Las API de organizaciones, evaluaciones, listas, usuarios y catálogo de administración responden 401 | **Desviación de DP-01** (decisión pendiente, ver revisión de la PR #60); el resto protegido |
| F2 | Contraseña incorrecta; cerrar sesión | RNF-03 | API (terminal) | Rechazo; la sesión deja de valer | Usuario existente con contraseña incorrecta y usuario inexistente: 401 «Credenciales incorrectas.» en ambos (no revela cuál falla). Tras `POST /api/logout` del evaluador, `/api/session` responde 401 | Pasa |
| F3 | Permisos por rol | RF-15, DP-07, RNF-03 | UI y API (terminal) | Administrador gestiona; evaluador responde; consultor solo lee | Cuentas creadas desde «Cuentas y roles». Consultor: lee organizaciones, puntaje y CSV (200); responder, crear organización, finalizar, usuarios y catálogo de administración → 403. Evaluador: responde (200); usuarios y catálogo de administración → 403 | Pasa |
| F4 | Organización y evaluación | RF-05, RF-06, RN-06 | UI | Se crean; tamaño > 25 con advertencia | Con 30 personas aparece «Esta organización supera el tamaño de una VSE (25 personas)» y se guarda. La evaluación de 29110-1-1 empieza en «0,0 % · No iniciado», con 5 sin responder y el aviso de lista preliminar. **Las 14 listas ofrecidas son preliminares, incluidas 3-1 y 5-3, que tienen revisión del equipo** | Pasa, con la desviación ya registrada en la PR #60 |
| F5 | Responder y registrar detalles | RF-07, RF-08, RF-12, RNF-01 | UI | Se guarda y recalcula | Cada valor se marca con **un clic** (RNF-01). Observación, acción de mejora y enlace se guardan y se muestran. El enlace `javascript:alert(1)` se rechaza con «Escribe un enlace HTTP o HTTPS válido». La respuesta guarda responsable y fecha automáticamente. El historial del ítem ORI-02 tiene 2 eventos | Pasa |
| F6 | Adjuntos | RF-08 (CA-08.2) | API (navegador) | PDF aceptado; otros rechazados | PDF de 2 KB → 201; `programa.exe` → 400; PDF de 5,5 MB → 413; nombre `../ruta.pdf` → 400; sin token CSRF → 403. Al adjuntar el PDF a la única C, «C sin evidencia» pasa de 1 a 0 | Pasa con el límite de 5 MB; **el requisito pide 10 MB** |
| F7 | Cálculo manual | RF-09, RN-05, RN-07 | UI y API (navegador) | `(C + 0,5×P)/(T − NA) × 100` | 1 C de 5 → 20,0 % «En inicio». Con C, P, NC, NA y una pendiente: (1 + 0,5)/(5 − 1) = **37,5 %** «En inicio» (coincide). Resultado por proceso calculado (Contexto 75 %, Perfil 0 %, Familia sin evaluar) | Pasa |
| F8 | Casos límite | DP-02, DP-03, DP-05, RN-05 | API (navegador) y UI | Reglas de la Tabla 4 y DP | Todo NA → sin porcentaje; la pantalla muestra «— % · Sin ítems aplicables». Todo NC → 0 % «En inicio». 2 C de 5 = 40 % «En progreso»; 3 C = 60 % «En progreso»; 4 C = 80 % «Casi conforme»; 5 C sin evidencias = 100 % «Casi conforme» con 5 evidencias faltantes; con 4 archivos y 1 enlace = 100 % «Conforme». Archivo y enlace cuentan como evidencia | Pasa |
| F9 | Finalizar | DP-08, RF-14 | UI y API (navegador) | Solo lectura | La app pide confirmación y, tras finalizar, quita los botones de respuesta y edición. Responder → 409 «Ítem ajeno o evaluación cerrada.»; adjuntar → 409 «La evaluación está finalizada.» Se conservan fecha, porcentaje y estado finales | Pasa |
| F10 | Tablero de la organización | RF-11, RF-12, RN-08 | UI y API (navegador) | Promedio simple; brechas con acción | Promedio 54,2 % = (62,5 + 0 + 100)/3, sin la norma con todo NA. 7 brechas, solo P y NC, con norma, código, pregunta, valor, responsable y acción | Pasa el cálculo. **Desviaciones:** la organización muestra el estado «En progreso» (RN-08 dice que no recibe estado); solo aparecen las 4 partes evaluadas, no las 14 (CA-11.1); no hay gráfico por norma (CA-11.2) ni filtros de brechas (CA-12.4); la brecha sin acción dice «Pendiente de definir» en lugar de «Sin acción definida» (CA-12.3) |
| F11 | Reporte | RF-13 | API (navegador) y Excel | PDF o XLSX legible | Solo CSV (`evaluacion-1.csv`, UTF-8 con BOM, separado por comas). Incluye organización, parte, versión, evaluador, fecha, porcentaje, estado, aviso y respuestas con evidencias y acción de mejora. Estado `progressing` en inglés, porcentaje `62.5` y fechas en UTC (`…Z`). **Al abrirlo en Excel de este equipo (configuración es-EC: separador `;`, decimal `,`), cada fila queda entera en la columna A** | **Falla** para su uso en Excel con configuración regional de Ecuador; además no cumple CA-13.1 (PDF/XLSX) |
| F12 | Reinicio y persistencia | RNF-02 | Terminal y API (navegador) | Datos conservados | Con el servicio detenido y vuelto a arrancar con el mismo comando y la misma base: siguen las 4 evaluaciones con sus porcentajes y estados (la 4 sigue finalizada), el adjunto `acta-prueba.pdf`, el promedio de 54,2 % y las 7 brechas. La sesión del administrador siguió válida tras el reinicio, porque las sesiones se guardan en la base | Pasa |

Observación adicional: la cuenta de evaluador respondió C en ORI-05 de la evaluación 1 durante F3, por eso esa evaluación queda en 62,5 % en F10 y F11.

## 3. Conclusión

La instalación local de `ce39d20` se reprodujo en un segundo equipo siguiendo `server/README.md`, con una incidencia de entorno (puerto ocupado) que se resolvió con la variable documentada `ISO29110_PORT`. El cálculo, los estados, las decisiones DP-02 a DP-05 y DP-08, los permisos por rol y la validación de adjuntos y enlaces funcionan como se especificó. Quedan como defectos o desviaciones para el equipo:

1. Las evaluaciones nuevas solo pueden usar listas preliminares (F4).
2. El reporte CSV no se abre en columnas en Excel con configuración es-EC, y no es PDF ni XLSX (F11).
3. El tablero asigna un estado a la organización y no muestra las 14 partes, el gráfico por norma ni los filtros de brechas (F10).
4. Los adjuntos tienen un límite de 5 MB en lugar de 10 MB (F6).
5. La biblioteca es pública, contra DP-01 (F1).
6. El arranque en un puerto ocupado termina con un error poco claro (incidencia 1).

Los datos se conservan tras reiniciar el servicio (F12). No se probaron la instalación con Docker Compose ni el acceso desde otro equipo de la red; la instalación local sin Docker es la que documenta `server/README.md`.

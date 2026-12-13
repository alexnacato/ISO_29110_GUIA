# Revisión de seguridad y accesibilidad (RNF-03 y RNF-07)

| Campo | Registro |
|---|---|
| Responsable | Ariel Llumiquinga (LT/AN) |
| Fecha | 13 de diciembre de 2026 |
| Versión revisada | PR #60, rama `feat/listas-evidencias-admin`, commit `ce39d20` |
| Entorno | Instalación local del registro [prueba_instalacion_ariel.md](prueba_instalacion_ariel.md) (PR #61), servicio en `http://127.0.0.1:8081` |
| Método | Inspección del código del servidor y de la app, pruebas contra la API con cuentas de cada rol, prueba en el navegador y cálculo de contraste con la fórmula de WCAG 2 |
| Criterios | CA-RNF03.1 a CA-RNF03.7 y CA-RNF07.1 a CA-RNF07.4 de `docs/requisitos.md` |

## 1. Seguridad (RNF-03)

| Criterio | Comprobación | Resultado | Estado |
|---|---|---|---|
| CA-RNF03.1 Entrar con credenciales correctas y con su rol | Inicio de sesión de las tres cuentas: administrador, evaluador y consultor | Cada cuenta entra con su rol. Se usa **nombre de usuario**, no correo como dice el criterio | Cumple; ajustar la redacción del criterio |
| CA-RNF03.2 Mensaje que no revela qué falló | Usuario existente con contraseña incorrecta y usuario inexistente | Mismo mensaje y código: 401 «Credenciales incorrectas.» | Cumple en el mensaje. **Hallazgo S1** sobre el tiempo de respuesta |
| CA-RNF03.3 Contraseñas con hash y sal | Inspección de `users.password_hash` y de `auth_store.dart` | Argon2id (`password_guard`) con sal y parámetros `m=65536, t=3, p=4`. Mínimo de 12 caracteres al crear cuentas. Ninguna contraseña legible | Cumple |
| CA-RNF03.4 Cada rol solo logra lo permitido | Matriz de la sección 2.2 probada contra la API (ver F3 de la prueba de instalación) | Consultor: solo lectura y exportación. Evaluador: responde; no administra. Administrador: todo | Cumple |
| CA-RNF03.5 Rechazo directo contra el servicio | Peticiones a la API sin usar la pantalla | 403 en escrituras de consultor y en administración de evaluador; 401 sin sesión; 403 sin token CSRF; 409 tras finalizar | Cumple |
| CA-RNF03.6 Cerrar sesión | `POST /api/logout` y nueva consulta | La sesión se borra del servidor y `/api/session` responde 401. Desactivar una cuenta o cambiar su rol también borra sus sesiones (pruebas `user_api_test.dart` y `auth_store_test.dart`) | Cumple |
| CA-RNF03.7 Sin secretos en el repositorio | Búsqueda en todas las ramas remotas de archivos `.env`, `.sqlite`, llaves y certificados, y de patrones de tokens (`ghp_`, `sk-`, `AKIA`, `BEGIN … KEY`) y contraseñas asignadas | Ninguno encontrado. Las únicas contraseñas son ficticias, dentro de `server/test/` (por ejemplo `clave-de-prueba-segura`). `*.sqlite` está en `.gitignore` | Cumple |

### Otros controles comprobados

- **Cookie de sesión:** `HttpOnly`, `SameSite=Strict`, `Path=/` y 8 horas de duración, controlada también en el servidor. `Secure` solo se activa con `ISO29110_SECURE_COOKIES=true`, como indica `server/README.md` para HTTPS.
- **Token de sesión:** aleatorio de 32 bytes. Solo se guarda su hash.
- **Exposición de red:** el servicio escucha únicamente en `127.0.0.1`.
- **Archivos estáticos:** `/../datos.sqlite`, sus variantes codificadas (`%2e%2e`, `%2f`) y `/assets/../../datos.sqlite` responden 404.
- **Adjuntos:**
  - se valida el nombre y la extensión;
  - se rechaza `../`;
  - el límite de tamaño se comprueba antes de leer todo el cuerpo;
  - la descarga se sirve como adjunto con `nosniff` y `no-store`.
- **Entradas inválidas:** JSON mal formado → 400 con mensaje controlado. Enlaces `javascript:` rechazados.
- **SQL:** las consultas con datos de usuario usan parámetros (`?`). Solo hay interpolación en nombres de tabla y columna fijos de las migraciones internas.
- **Encabezados:** `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff` y `Cache-Control: no-store` en la API.

### Hallazgos de seguridad

| ID | Severidad | Hallazgo | Evidencia | Propuesta |
|---|---|---|---|---|
| S1 | Media | **El tiempo de respuesta revela si un usuario existe.** Con un usuario inexistente el servidor no calcula Argon2id | Promedio de 5 intentos: usuario existente 399 ms, inexistente 4 ms | Verificar contra un hash ficticio cuando el usuario no existe, para igualar el tiempo |
| S2 | Media | **Sin límite de intentos de inicio de sesión.** No hay bloqueo temporal ni demora creciente | 15 intentos fallidos seguidos procesados en 7 s, todos 401 | Limitar intentos por usuario y por dirección (por ejemplo, 5 por minuto) con espera creciente |
| S3 | Baja | Sin `Content-Security-Policy` ni `Referrer-Policy` | Encabezados de `/` | Añadirlas al servir la app, comprobando que Flutter Web siga funcionando |
| S4 | Baja | Un puerto ocupado termina el servicio con una traza que menciona «permisos» | Incidencia 1 de la prueba de instalación | Capturar el error y mostrar un mensaje claro |
| S5 | Decisión | La biblioteca y las fichas se sirven sin sesión, contra DP-01 | F1 de la prueba de instalación | Registrar la decisión del CL o volver a exigir sesión |

Con la instalación limitada a `127.0.0.1`, S1 y S2 tienen poco impacto. Pasan a ser relevantes si el sistema se publica en un servidor accesible desde la red, como prevé `docs/diseno_software.md` para la revisión del docente.

## 2. Accesibilidad (RNF-07)

| Criterio | Comprobación | Resultado | Estado |
|---|---|---|---|
| CA-RNF07.1 Contraste ≥ 4,5:1 (texto normal) y ≥ 3:1 (texto grande) | Cálculo con los colores de `app/lib/design/app_theme.dart` y `ui.dart` (tabla 2.1) | El texto principal cumple con holgura. Fallan el gris `muted` en textos pequeños e indicaciones de campos, y las etiquetas de estado ámbar y roja | **No cumple** (A1) |
| CA-RNF07.2 Texto alternativo en imágenes, íconos y gráficos | Inspección del código y del DOM | No hay imágenes. Los botones de ícono tienen `tooltip` («Administración», «Evaluaciones», «Cerrar sesión», «Descargar reporte CSV»…). El indicador circular del tablero tiene `semanticsLabel` y su valor escrito. **La capa de accesibilidad de Flutter está desactivada al cargar:** el DOM solo expone el botón «Enable accessibility» y la página declara `lang="en-US"` | Parcial (A2, A3) |
| CA-RNF07.3 Navegación con teclado y foco visible | Recorrido con Tab en la pantalla principal | Los íconos del encabezado reciben el foco con un resaltado de fondo tenue. No se completó el recorrido de biblioteca, ficha, mapa, lista y tablero: en la vista emulada del navegador de pruebas el foco dejó de verse tras unos pasos y Enter no activó nada | **Pendiente de prueba manual** (A4) |
| CA-RNF07.4 Color acompañado de texto o símbolo | Revisión de etiquetas de estado, respuestas y tablero | Cada estado tiene su nombre escrito («Conforme», «En inicio», «En revisión», «NC», «P»), y el porcentaje se muestra con número | Cumple |

### 2.1 Contraste medido

| Texto | Fondo | Relación | Umbral para texto normal |
|---|---|---|---|
| `ink` #16241D | `paper` #F2F6F1 | 14,74:1 | Cumple |
| `body` #4A5A51 | `paper` / `surface` / `raised` | 6,69 / 7,31 / 6,49:1 | Cumple |
| Blanco | `green` #17624A (botones) | 7,29:1 | Cumple |
| `green` #17624A | `surface` / `paper` | 7,29 / 6,67:1 | Cumple |
| Etiqueta «ok» #1C7A4D | #E4F1EA | 4,59:1 | Cumple |
| Etiqueta de acento #8A5A0B | #FBEDD6 | 5,13:1 | Cumple |
| **`muted` #84968C** | `surface` #FFFFFF | **3,12:1** | Falla (solo válido para texto grande) |
| **`muted` #84968C** | `paper` #F2F6F1 | **2,86:1** | Falla |
| **`muted` #84968C** | `raised` #EDF3EE | **2,78:1** | Falla |
| **Etiqueta «warn» #B26A12** («En revisión», «En progreso») | #FBEDD6 | **3,66:1** | Falla |
| **Etiqueta «danger» #C0462D** («En inicio», «NC») | #FBE6DF | **4,21:1** | Falla |

`muted` aparece en 18 lugares del código de la app, entre ellos las indicaciones y etiquetas de los campos de formulario («Usuario», «Contraseña», «Buscar por código, título o ficha»), con tamaños de 11 a 13 px.

### Hallazgos de accesibilidad

| ID | Hallazgo | Propuesta |
|---|---|---|
| A1 | Contraste insuficiente de `muted` y de las etiquetas ámbar y roja | Oscurecer `muted`, por ejemplo a #5F6F66 (4,87:1 sobre `paper`, 4,72:1 sobre `raised`, 5,31:1 sobre blanco) y los tonos `warn` y `danger` de las etiquetas, y repetir el cálculo |
| A2 | La capa de semántica de Flutter solo se activa si el usuario encuentra y pulsa «Enable accessibility», un botón invisible y en inglés | Activarla al iniciar la app (`SemanticsBinding.instance.ensureSemantics()`) y comprobar con un lector de pantalla |
| A3 | La página declara `lang="en-US"` y la app no fija un idioma, así que un lector de pantalla leería el español con pronunciación inglesa | Declarar `lang="es"` en `web/index.html` y fijar `locale: Locale('es')` con las traducciones de Material |
| A4 | Foco visible poco marcado y recorrido con teclado sin completar | Reforzar el indicador de foco en el tema. Repetir el recorrido manual en un navegador normal, sin emulación, por las cinco pantallas del criterio |

## 3. Conclusión

**Seguridad:** RNF-03 se cumple en sus siete criterios para la instalación local. Quedan dos mejoras de severidad media (S1 y S2), necesarias antes de exponer el servicio a la red, y la decisión pendiente sobre DP-01 (S5).

**Accesibilidad:** RNF-07 no se cumple todavía:

- el contraste falla en textos secundarios y en dos tipos de etiquetas (A1);
- la semántica para lectores de pantalla no está activa por defecto (A2);
- el idioma declarado es inglés (A3);
- falta el recorrido manual completo con teclado (A4).

Los cambios propuestos son pequeños: colores del tema, una línea de activación de semántica y el idioma. Se recomienda corregirlos antes de la versión final y repetir esta revisión.

No se usó un lector de pantalla real ni se midió el contraste píxel a píxel de cada pantalla. El cálculo se hizo con los colores declarados en el tema.

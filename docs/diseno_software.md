# Diseño técnico de la aplicación ISO/IEC 29110

**Autor:** Alexander Ñacato. **Estado:** diseño actualizado para revisión de Ariel y Jerson. **Fecha:** 2026-12-07. Base: requisitos v1.0 integrados en la PR #9 y validación del cliente registrada en la PR #19. Las decisiones DP-01–DP-09 están aceptadas en esa línea base.

## 1. Alcance y decisiones

La aplicación es Flutter Web. Se entrega como sistema instalable en un equipo de prueba: una interfaz web compilada y un servicio HTTP local. Esta opción permite desarrollar y probar sin contratar alojamiento. La elección de un servidor público, dominio y certificados se registra cuando el equipo disponga de ellos; ninguna prueba de despliegue externo se declara ejecutada antes de hacerlo.

El servicio usa Dart con [Shelf](https://pub.dev/packages/shelf) y [SQLite](https://pub.dev/packages/sqlite3). La base se guarda fuera de los archivos estáticos de Flutter. El contenido de normas se consulta desde la base; una ficha o ítem añadido por un administrador aparece al volver a consultar, sin recompilar el cliente. Los JSON de `app/assets/` sirven como catálogo inicial y solo se importan cuando el contenido haya sido revisado. Una importación repetida no debe duplicar códigos ni reemplazar cambios del administrador sin una operación explícita.

Las contraseñas se almacenan con Argon2id mediante [password_guard](https://pub.dev/packages/password_guard), sal aleatoria y parámetros incluidos en el hash; nunca en texto claro. Se eligió una implementación Dart que funciona en Windows sin cargar una biblioteca nativa adicional. El servicio identifica sesiones mediante tokens opacos aleatorios almacenados como hash y enviados en cookie `HttpOnly` y `SameSite`. En alojamiento HTTPS la cookie también es `Secure`. Toda operación que modifica datos exige sesión y protección CSRF. Las contraseñas y tokens no se guardan en Git ni en los registros de la aplicación.

Las tablas y API se implementan en PR posteriores y se prueban con una instalación real. Ariel revisa seguridad y trazabilidad; Jerson verifica los pasos de uso frente a los requisitos validados.

## 2. Capas y responsabilidades

| Capa | Contenido | Regla |
|---|---|---|
| Presentación | Flutter Web: catálogo, mapa, ficha, evaluación, tablero, reporte y administración. | Muestra datos y errores; no decide permisos ni calcula resultados definitivos. |
| Negocio | Servicio Dart: validación de estados, cálculo, permisos, historial y generación de reporte. | Las mismas reglas se aplican a la API aunque alguien llame al servicio sin la interfaz. |
| Datos | SQLite y directorio privado de evidencias. | Consultas parametrizadas, claves foráneas, unicidad y transacciones para escrituras relacionadas. |

La interfaz se conecta a rutas `/api/...` del mismo origen que sirve el sitio. El servicio rechaza una petición no autorizada aunque el cliente haya mostrado por error un botón. La configuración del entorno (puerto, ruta de base, ruta de evidencias y modo HTTPS) se recibe por variables documentadas, sin secretos en el repositorio.

## 3. Navegación y flujos

1. **M1–M3, RF-01–RF-04/RF-16:** inicio de sesión obligatorio (DP-01) → catálogo → grupo o búsqueda/mapa → ficha → fuente oficial. La búsqueda debe considerar código, título y contenido de la ficha sin distinguir mayúsculas ni tildes; la búsqueda actual por código/título requiere esa ampliación. La ficha distingue acceso gratuito, de pago o institucional. Sin fuente revisada muestra «Ficha en revisión» y no habilita el enlace. Las 14 fichas y enlaces se cargan tras la revisión de contenido de Ariel; Jerson los prueba uno a uno.
2. **M4, RF-05/RF-06/RF-14:** evaluador inicia sesión → crea o elige organización (el tamaño mayor que 25 se acepta con advertencia) → elige el perfil objetivo de Entrada, Básico, Intermedio o Avanzado → crea o continúa la evaluación en curso de una norma y una versión fija de su lista → responde C/P/NC/NA por ítem → añade evidencias, responsable, fecha y observación → guarda → cierra y reabre. El motivo de NA es opcional; una respuesta admite varias evidencias, cada una con descripción. Cada modificación crea un evento de historial; la respuesta vigente es la última versión aceptada. Una evaluación finalizada es inmutable y el avance posterior se registra en otra evaluación (DP-08).
3. **M5:** tablero lee respuestas guardadas; agrupa por parte/proceso/organización y calcula el porcentaje con `((C + 0,5 × P) / (T − NA)) × 100`. El denominador incluye los ítems sin responder y excluye NA (DP-04); debe mostrar cuántos faltan. Si todos son NA no calcula porcentaje (DP-02). Un 0 % con respuestas NC corresponde a «En inicio» (DP-03). El estado se determina con el porcentaje exacto y solo el número visible se redondea (DP-06). Se exige evidencia en cada C para mostrar «Conforme» (DP-05). El agregado de organización es un promedio simple de la evaluación más reciente de cada norma (DP-09). Las brechas NC/P enlazan a los ítems y a una acción de mejora guardada.
4. **M6:** reporte se genera desde una evaluación guardada e identificada, con fecha, organización, responsable, norma, porcentaje, estado, brechas y referencias. El reporte y el tablero usan el mismo cálculo del servicio.
5. **M7:** administrador gestiona usuarios, normas/partes, apartados e ítems. Los cambios quedan auditados y se ven al volver a cargar. Evaluador gestiona sus evaluaciones; consultor puede ver catálogo, tablero, brechas e historial y exportar reportes, siempre en solo lectura (DP-07). Jerson prueba las tres cuentas y solicitudes denegadas directamente contra la API.

## 4. Entidades y reglas de datos

| Entidad | Campos y relaciones mínimas | Restricción principal |
|---|---|---|
| Usuario | ID, nombre, identificador de acceso, hash de contraseña, rol, activo | Identificador único; rol `administrador`, `evaluador` o `consultor`. |
| Sesión | ID, usuario, hash de token, creación y expiración | Revocable y con caducidad. |
| Parte | Código, título, grupo, edición, estado de contenido | Código único; se conserva la identidad de cada una de las 14 partes iniciales. |
| Fuente | Parte, URL, tipo de acceso, fecha de consulta, cita, estado de revisión | HTTPS y fuente trazable; no se adjuntan PDF protegidos. |
| Apartado e ítem | Parte, código/ID único, texto, proceso/actividad, orden, fuente y versión | IDs únicos; un cambio posterior no altera la definición usada por una evaluación anterior. |
| Organización | ID, nombre, tamaño, perfil objetivo y datos necesarios para la evaluación | El tamaño mayor que 25 se guarda con advertencia; el perfil se elige de la lista fija. |
| Evaluación | Organización, norma/parte, versión de lista, creador, evaluador, inicio, actualización y estado | Una evaluación corresponde a una norma; fecha y responsable verificables; la versión de lista queda fijada. |
| Respuesta | Evaluación, ítem, C/P/NC/NA, responsable, fecha, observación, motivo NA opcional y acción de mejora | Una respuesta vigente por par evaluación–ítem; la acción de mejora se guarda para brechas P/NC. |
| Evento de respuesta | Respuesta, estado y datos anteriores/nuevos, autor y fecha | Solo se agrega; sirve de historial. |
| Evidencia | ID, respuesta, nombre, tipo, tamaño, descripción, ruta privada o URL, autor y fecha | Varias evidencias por respuesta; archivo fuera del sitio público; PDF, PNG, JPG, DOCX o XLSX hasta 10 MB; enlace HTTP(S). |

La creación de una respuesta y su evento de historial ocurre en una misma transacción. También se usan transacciones al crear evaluación con su versión de lista y al modificar contenido relacionado. SQLite activa claves foráneas y restricciones de unicidad. El servidor valida el rol y la pertenencia de la evaluación en cada lectura/escritura.

## 5. Permisos del servicio

| Acción | Administrador | Evaluador | Consultor |
|---|:---:|:---:|:---:|
| Leer catálogo y fuentes publicadas | Sí | Sí | Sí |
| Crear/editar organización y evaluación asignada | Sí | Sí | No |
| Responder y adjuntar evidencia en evaluación asignada | Sí | Sí | No |
| Ver tablero y exportar reporte de evaluación autorizada | Sí | Sí | Sí, solo lectura autorizada |
| Gestionar usuarios, partes, apartados e ítems | Sí | No | No |

En la instalación académica compartida, un consultor autenticado puede leer las evaluaciones de las organizaciones cargadas, su tablero, brechas, historial y reportes; la API le deniega toda escritura. Si se requiere separar organizaciones entre consultores, se añadirá una asignación explícita antes de usar datos de terceros. Un usuario desactivado pierde acceso al servicio en la siguiente petición. Las acciones de administración dejan autor, fecha y cambio registrado.

## 6. Pruebas, respaldo e instalación

- Pruebas de dominio: cuatro respuestas, NA, cero respuestas, todos NA, umbrales 39/40/79/80/99/100, evidencia y actualización con historial.
- Pruebas de API: guardar y reabrir; IDs repetidos; permisos permitidos y denegados para los tres roles; descarga de evidencia ajena; contenido nuevo sin reconstruir Flutter.
- Pruebas de interfaz: búsqueda, mapa, 14 fichas y enlaces, teclado, flujo de evaluación, tablero y reporte. Jerson registra versión, pasos, resultado esperado y observado; Ariel revisa cálculo y seguridad.
- Respaldo: copia consistente de SQLite mediante su mecanismo de backup y copia del directorio privado de evidencias; restaurar ambos en un entorno de prueba antes de declarar el procedimiento válido.
- Instalación: compilar Flutter Web, iniciar el servicio Dart con rutas de datos configuradas y crear el primer administrador por un comando de inicialización que exige una contraseña proporcionada fuera de Git. Para la revisión del docente desde otro equipo se desplegará una instancia compartida por HTTPS con SQLite y evidencias en el servidor; se entregará por canal privado una cuenta de prueba, sin publicar credenciales en Git. El enlace, las cuentas y la prueba desde otro equipo se registrarán al realizar el despliegue; una URL local no cumple por sí sola CA-RNF02.2 ni RD-09.2.

## 7. Trazabilidad y pendientes

| Requisito/hito | Componente previsto | Evidencia que cerrará el trabajo |
|---|---|---|
| RF-01–RF-04 / M1–M3 | Catálogo Flutter, archivos de fichas, API de fuentes | 14 fichas revisadas, búsqueda/mapa y 14 enlaces probados por Jerson. |
| RF-05/RF-06/RF-14 / M4 | Servicio de evaluaciones, SQLite, pantalla de respuestas | Evaluación guardada y reabierta; 14 listas revisadas y casos de Jerson. |
| M5 | Servicio de cálculo y tablero Flutter | Pruebas de límites y comparación manual. |
| M6 | Generador de reporte del servicio | Archivo abierto y cotejado con evaluación guardada. |
| M7 | Servicio de usuarios/contenido y pantalla de administración | Tres roles probados en API; alta de contenido visible sin recompilar. |
| RNF-01–RNF-07 | Pruebas de uso, seguridad, rendimiento, instalación y accesibilidad | Mediciones y resultados reales en el equipo/versión de prueba. |

**Pendientes ajenos a Alexander:** Leidy registra plan y avance real; Ariel publica requisitos, trazabilidad y matriz de 14 fuentes, revisa fichas y diseño; Jerson valida requisitos y ejecuta casos/aceptación. **Pendientes propios:** implementar y probar el servicio, M4–M7, completar integración de datos aprobados, despliegue reproducible y manual técnico. Ninguna revisión, enlace probado o aceptación se marca realizada sin evidencia.

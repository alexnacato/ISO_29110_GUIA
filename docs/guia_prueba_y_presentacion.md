# Guía detallada de prueba y presentación de ISO/IEC 29110

> **¿Es tu primera vez y no conoces la aplicación?** Empieza por la [guía para principiantes, paso a paso](guia_principiante_recorrido.md). Explica cada módulo con palabras sencillas y te indica qué pulsar. Este documento es una referencia más extensa para preparar una presentación y hacer comprobaciones adicionales.

Este recorrido empieza en una instalación de prueba. Al terminar podrás mostrar cómo una organización pasa de consultar una norma a publicar una evaluación con roles, evidencia, resultados y reportes. Los ejemplos usan información ficticia.

**Orden de la demostración:** biblioteca → cuentas y organización → roles → enunciado del trabajo → evaluación → tablero → cierre → consulta del cliente → reportes. La última parte cubre mantenimiento del catálogo y pruebas adicionales.

### Qué hace la aplicación

La aplicación ayuda a **consultar la familia ISO/IEC 29110 y evaluar cómo una organización aplica las prácticas de una parte de la norma**. El equipo registra sus respuestas y evidencias, el servidor calcula los resultados y el cliente puede consultar el corte finalizado. Es una autoevaluación académica. La ficha oficial enlazada es la referencia para consultar la norma.

| Pantalla | Qué registra o muestra | Cómo comprobarlo |
|---|---|---|
| Biblioteca y mapa | Fichas, edición publicada, tipo de acceso, actualizaciones y estructura de la lista. | Abre una ficha gratuita y otra de pago. |
| Administración | Cuentas, roles por organización, familias, fichas y versiones de listas. | Crea un equipo de prueba e inicia sesión con dos roles distintos. |
| Enunciado del trabajo | Alcance, entregables y un PDF opcional de la organización. | El cliente guarda el enunciado y un integrante del equipo lo consulta. |
| Evaluación | Resultado por pregunta, rol que aporta, responsable, fecha, observación, acción de mejora y evidencias. | Guarda una respuesta en un borrador y vuelve a abrirla desde otra sesión autorizada. |
| Tablero | Cumplimiento, pendientes, brechas, aportes por rol e historial de cortes. | Cambia una respuesta en el borrador y compara el resultado con el cálculo del apartado 9. |
| Reportes | La información guardada de una evaluación en PDF, Excel o CSV. El tablero también exporta el PDF consolidado de la organización. | Descarga un reporte y compáralo con el corte abierto. |

Los usuarios, organizaciones y evaluaciones se guardan en SQLite. Las respuestas incluyen referencias a las evidencias, que se conservan en el volumen de Docker. Cerrar el navegador, reiniciar el servicio o volver a compilar conserva ese volumen. La versión de la lista y la evaluación quedan asociadas para que puedas explicar de dónde salió cada resultado.

## 1. Comprueba la instalación de prueba

Abre [http://localhost:8081](http://localhost:8081). Es la instancia `iso29110_prueba_cero`. La instalación habitual usa el puerto 8080 y tiene su propio volumen. Usa la misma dirección `localhost:8081` durante toda la demostración.

Desde PowerShell, en la carpeta del proyecto:

```powershell
docker compose -p iso29110_prueba_cero ps
(Invoke-WebRequest -Uri 'http://localhost:8081/' -UseBasicParsing).StatusCode
Invoke-RestMethod 'http://localhost:8081/api/library/checklists/29110-5-1-2'
```

**Esperado:** el servicio está en ejecución, la página devuelve `200` y la consulta pública devuelve la versión activa, el número de preguntas y sus apartados. Si la instancia está detenida, en la misma carpeta ejecuta:

```powershell
$env:HOST_PORT = '8081'
docker compose -p iso29110_prueba_cero up -d --build app
```

El comando anterior conserva el contenido que ya hayas creado en esa instancia. Para repetir el recorrido con otra base vacía, usa desde el principio otro nombre de proyecto y un puerto libre. Por ejemplo, `iso29110_segunda_prueba` y `8082`. Sustituye ese nombre también en los comandos de administración. Así podrás conservar ambas pruebas.

Prepara un PDF de una página con el título **Enunciado de trabajo de Mesa de Ayuda** y, si quieres probar los archivos de evidencia, otro con el título **Alcance acordado de Mesa de Ayuda**. Usa contenido ficticio y nombres sencillos, como `Enunciado-demo.pdf` y `Alcance-demo.pdf`.

## 2. Biblioteca, mapa y acceso a las normas (M1–M3)

1. Abre la aplicación sin iniciar sesión. Busca `29110-5-1-2` por código y luego prueba una búsqueda por nombre, como `Perfil Básico`.
2. Selecciona una categoría y limpia el filtro. Abre **Mapa de la familia** y entra a una ficha desde el mapa.
3. En la ficha del Perfil Básico de software, comprueba la edición **2025**, el acceso **Gratuito** y el enlace a la edición publicada. Pulsa **Consultar estructura de la lista**. En la instalación inicial muestra **47 preguntas en total** y el conteo por apartado. Para leer o responder las preguntas, entra a **Evaluaciones**.
4. Compara tres casos de acceso:

   | Parte | Qué debes comprobar |
   |---|---|
   | 29110-1-2 | La ficha puede mostrar revisión editorial y, a la vez, indicar que el documento publicado es gratuito. [ISO](https://www.iso.org/standard/85338.html) |
   | 29110-3-2 | La edición 2018 es de pago y su enmienda de 2025 tiene un enlace propio. [ISO](https://www.iso.org/standard/62732.html) |
   | 29110-5-6-2 | El enlace principal lleva al informe técnico publicado de 2014, gratuito. El proyecto de reemplazo figura aparte con su estado de publicación. [Edición publicada](https://www.iso.org/standard/63371.html) · [Proyecto](https://www.iso.org/standard/86342.html) |

5. Si desde la biblioteca intentas abrir **Evaluaciones** sin una sesión, comprueba que se solicite iniciar sesión.

**Qué explicar:** la biblioteca orienta al usuario sobre qué documento consultar, qué edición está disponible y cómo se accede a ella. La revisión de la ficha, la publicación de la norma y el estado de la lista de evaluación son tres datos distintos. Consulta el [registro de fuentes oficiales](catalogo/fuentes.md).

## 3. Crea el administrador y las cuentas de prueba (M7)

Si esta base todavía no tiene usuarios, crea el primer administrador desde la terminal:

```powershell
docker compose -p iso29110_prueba_cero exec app dart run bin/init_admin.dart /data/datos.sqlite admin@ejemplo.com "Alex"
```

Escribe una contraseña propia de al menos 12 caracteres. La terminal oculta lo que escribes. Si aparece **El administrador inicial ya existe**, usa la cuenta que inicializaste antes. Recompilar o reiniciar conserva la base.

1. Entra a la web con el administrador. Comprueba primero que una contraseña incorrecta muestre el mensaje de acceso inválido.
2. Abre **Administración → Cuentas y roles**. En el formulario **Nuevo usuario**, comprueba que un correo inválido o una contraseña corta impidan guardar.
3. Crea estas cuentas con contraseñas de prueba distintas y guárdalas fuera de este documento. El rol de cuenta determina el acceso general. Los roles GP, LT, AN, DIS, PR, ET y CL se asignan por organización en el paso siguiente.

   | Cuenta de ejemplo | Rol de cuenta | Roles del Perfil Básico para la demostración |
   |---|---|---|
   | `lider@ejemplo.com` — María | Evaluador | GP (Gestor del proyecto) y LT (Líder técnico) |
   | `analisis@ejemplo.com` — Ana | Evaluador | AN (Analista) y DIS (Diseñador) |
   | `equipo@ejemplo.com` — Diego | Evaluador | PR (Programador) y ET (Equipo de trabajo) |
   | `cliente@ejemplo.com` — Elena | Consultor | CL (Cliente) |

**Esperado:** las cuatro cuentas aparecen activas. Puedes editar el nombre y correo, cambiar el rol de cuenta, desactivar una cuenta o restablecer su contraseña desde el icono de llave. Reserva esas acciones para las comprobaciones del final, de modo que las cuentas principales sigan disponibles durante el recorrido.

## 4. Crea la organización y asigna su equipo (M4 y M7)

1. Con el administrador, abre **Evaluaciones → Nueva organización**. Registra **Mesa de Ayuda Demo**, **5 personas** y el perfil objetivo **Básico**.
2. Vuelve a **Administración → Roles del Perfil Básico**. Selecciona la organización y asigna los roles de la tabla anterior, una cuenta a la vez. Pulsa **Guardar roles** después de cada asignación.
3. Comprueba que la cuenta consultora solo acepta **CL**. Vuelve a seleccionar cada cuenta para comprobar que sus roles quedaron guardados.
4. Opcionalmente crea otra cuenta evaluadora sin asignarle roles en esta organización. Inicia sesión con ella y comprueba que **Mesa de Ayuda Demo** no aparece entre sus organizaciones.

**Qué explicar:** desde que guardas la primera asignación, esta organización usa acceso por equipo. El administrador conserva acceso y cada integrante accede según su rol en esa organización. Usa **Cerrar sesión** al cambiar de cuenta o usa perfiles de navegador separados para mantener varias sesiones.

## 5. El cliente entrega el enunciado del trabajo (M4)

1. Entra como **Elena (CL)**, abre **Evaluaciones** y selecciona **Mesa de Ayuda Demo**.
2. Pulsa **Enunciado del trabajo**. Escribe **Mesa de ayuda para registrar solicitudes** como título. En **Alcance y entregables**, anota: «Registrar solicitudes, asignar un responsable y consultar su estado. Entregar la aplicación, instrucciones de uso y un acta de aceptación».
3. Adjunta opcionalmente `Enunciado-demo.pdf` y pulsa **Guardar enunciado**. Debe aparecer la confirmación y, si cargaste el PDF, la opción para descargarlo. El límite es 5 MB.
4. Entra como **María (GP/LT)** y vuelve a abrir el enunciado. Comprueba que puede leerlo y descargar el PDF. **Ana (AN/DIS)** también puede consultarlo, pero no dispone del formulario para guardarlo.

**Qué explicar:** el enunciado define el alcance y los entregables que el equipo revisará durante la evaluación. El permiso del cliente para entregarlo es específico de este formulario. Los borradores de evaluación siguen reservados al equipo.

## 6. Evalúa el Perfil Básico en un borrador compartido (M4)

1. Entra como **María (GP/LT)**. En **Evaluaciones**, elige la organización, busca `29110-5-1-2` en **Listas disponibles** y pulsa **Iniciar**. Anota la versión de la lista.
2. Despliega **Parámetros de evaluación**. En cada pregunta identifica el código, el proceso, lo que se busca comprobar, la evidencia esperada y el rol responsable.
3. En **BAS-01**, sobre el resultado que debe entregar el proyecto, elige **Cumple**. Intenta guardar sin escoger rol y comprueba que no se guarda. Elige **GP**, escribe **María** como responsable de la práctica y guarda. Si presentas el alcance como cumplido, adjunta el documento ficticio que lo respalda.
4. Abre **Archivos de evidencia** de esa respuesta. Adjunta `Alcance-demo.pdf` con una descripción de lo que demuestra. Prueba abrir o descargar el archivo. También puedes probar añadir un enlace HTTP(S) con descripción y eliminar ese enlace de prueba. Los archivos de evidencia admiten PDF, PNG, JPG/JPEG, DOCX y XLSX de hasta 10 MB.
5. Cierra sesión y entra como **Ana (AN/DIS)**. Abre el mismo listado, pulsa **Continuar** y verifica que se trata del borrador de la organización, sin crear otro. Busca **BAS-23**, sobre el registro de las necesidades del software. Elige **Parcial**, rol **AN**, responsable **Ana** y escribe «Las necesidades principales están registradas, falta validar sus prioridades». Como acción de mejora, anota «Validar las prioridades con el cliente y guardar el acta». Comprueba que **Parcial** sin observación se rechaza.
6. Como Ana, comprueba que el borrador muestra las preguntas de sus roles y que no ofrece **Finalizar evaluación**. El selector de rol de la respuesta solo ofrece los roles permitidos para esa pregunta y esa cuenta. El filtro de preguntas no asigna el rol de la respuesta.
7. Entra como **Diego (PR/ET)**, continúa el mismo borrador y abre **BAS-22**, sobre la preparación del entorno de desarrollo. Elige **No cumple**, rol **PR**, responsable **Diego** y describe la brecha: «El equipo aún no dispone de instrucciones reproducibles para preparar el entorno». Añade «Documentar la instalación y probarla en otro equipo» como acción de mejora.
8. Como Diego, comprueba que no puedes cerrar el corte. Como **Elena (CL)**, comprueba que el borrador no aparece entre sus evaluaciones. Vuelve a entrar como María para ver el conjunto de respuestas del equipo.

| Resultado | Cuándo usarlo | Efecto en el cálculo |
|---|---|---|
| **C · Cumple** | La práctica está completa. Adjunta la evidencia que lo respalda. | 1 punto |
| **P · Cumple parcialmente** | Se comprueba una parte de la práctica. Describe qué falta en la observación. | 0,5 puntos |
| **NC · No cumple** | La práctica aplica, pero no se realiza o no se pudo demostrar. Describe la brecha. | 0 puntos |
| **NA · No aplica** | La práctica queda fuera del alcance por un motivo comprobable. Registra la justificación. | Se excluye del denominador |
| **Sin responder** | La pregunta aún no se ha evaluado. | Sigue pendiente y permanece en el denominador |

**Comprobación de NA:** utiliza el caso controlado del apartado 9 para demostrar una exclusión real del alcance ficticio. Una pregunta pendiente de revisar o sin evidencia no se debe convertir en NA para elevar el porcentaje.

**Prueba adicional de aceptación (BAS-44).** En un corte nuevo que use `preliminar-original-2026-12-14-v3`, abre **BAS-44** con María y selecciona **GP**. Si el cliente firmó el acta o envió una aceptación que identifica la entrega, regístrala como evidencia de **Cumple**. Si solo hay constancia de recepción, usa **Parcial** y explica qué falta. El cliente emite la aceptación y GP comprueba y registra la evidencia. Haz esta prueba después del cálculo de ejemplo si quieres reproducir exactamente sus tres respuestas.

Si la organización ya tenía un borrador compartido en la versión `preliminar-original-2026-12-12-v2`, **Continuar** abre ese borrador con sus preguntas originales. En v2, BAS-44 figura solo con **CL** y queda sin opción de respuesta. Guarda ese corte para el historial y crea un corte nuevo para probar la versión corregida. Si se activó manualmente otra lista para esta parte, comprueba en Administración cuál está activa antes de iniciar.

## 7. Interpreta el tablero, cierra y verifica los reportes (M5 y M6)

1. Como **María**, ve a **Evaluaciones → Ver tablero**. Revisa la última evaluación por parte, la distribución de respuestas, el desglose por rol, las brechas y las acciones de mejora. Filtra las brechas por norma, proceso o valor.
2. Si seguiste el ejemplo en la lista de **47 preguntas** y guardaste solo **BAS-01 = C**, **BAS-23 = P** y **BAS-22 = NC**, el cálculo es:

   ```text
   (1 + 0,5 × 1) ÷ (47 − 0) × 100 = 3,2 % al mostrar un decimal
   Pendientes: 44. Brechas: 2 (una P y una NC). Estado: En inicio.
   ```

   El porcentaje bajo refleja un corte parcial de la demostración. El estado **Conforme** exige 100 % y evidencia en todos los ítems que cumplen. El cálculo y sus rangos son académicos y sirven para orientar las mejoras.
3. Abre el borrador y pulsa **Finalizar evaluación**. Antes de confirmar, revisa el aviso de preguntas pendientes y de respuestas **Cumple** sin evidencia, si corresponde. Confirma para publicar el corte.
4. Vuelve a abrirlo y comprueba que se pueden consultar las respuestas y evidencias guardadas, pero ya no se pueden modificar. Si quieres demostrar evolución, inicia otro corte, mejora una respuesta y ciérralo. El corte anterior debe seguir en el historial con sus propios datos.
5. Entra como **Elena (CL)**. Comprueba que ahora aparece el corte finalizado, que puede consultarlo y que no tiene controles para responder ni para crear otra evaluación.
6. Desde el corte finalizado abre **Descargar reporte** y prueba **PDF**, **Excel (XLSX)** y **CSV**. Comprueba que se abren y que presentan la misma organización, parte, versión y respuestas. Abre también **Ver tablero → Descargar reporte consolidado PDF**.
7. En el CSV, usa punto y coma como separador si tu hoja de cálculo no lo detecta. Contrasta el porcentaje, las brechas y un archivo de evidencia con la evaluación original. Comprueba que los reportes reflejan el corte que acabas de abrir.

**Qué explicar:** el flujo va del enunciado a la evidencia, de la evidencia a un resultado y del resultado a un plan de mejora. El cierre convierte el borrador en un registro consultable por el cliente.

## 8. Prueba el mantenimiento de la biblioteca y la seguridad de cuentas (M7)

Haz estas comprobaciones al terminar el recorrido principal. Utiliza cuentas y fichas de laboratorio para que puedas desactivarlas o archivarlas sin interrumpir la demostración.

### Familias, fichas y listas

1. En **Administración → Familias y fichas públicas**, crea la familia con código `DEMO` y nombre **Catálogo de laboratorio**.
2. Pulsa **Publicar ficha** y elige esa familia. Usa el código `DEMO-01`, título **Control de entregas de prueba**, categoría **Prácticas de laboratorio** y edición **Ejercicio 1**. Completa introducción, propósito, perfiles, contenido y cita con información ficticia. Como enlace fuente, usa [la ficha oficial del Perfil Básico](https://www.iso.org/standard/82669.html) y aclara en el contenido y la cita que el ejercicio es propio y solo toma esa ficha como referencia. Selecciona **Libre** y anota la fecha real de consulta.
3. Vuelve a la biblioteca para comprobar que la ficha aparece por búsqueda y en el mapa. Abre su ficha y consulta la estructura. Antes de activar una lista, debe indicar que aún no hay una lista activa.
4. En la ficha administrada abre el menú **Gestionar lista de verificación**. Crea una versión con el código de la parte, sus apartados, preguntas, evidencias esperadas, rol y fuente. El [apartado 9](#9-caso-de-control-para-comprobar-el-cálculo-y-na) propone una lista completa de cuatro preguntas.
5. Dentro de una pregunta despliega **Parámetros específicos de la pregunta**. Añade el criterio para el resultado que quieras distinguir. Puedes dejar en blanco los demás para usar la guía general.
6. Guarda la versión, comprueba que se identifica como **preliminar**, y luego usa **Activar para nuevas evaluaciones**. Abre la ficha de nuevo y verifica que se ve la estructura activa. Activa una versión posterior solo después de realizar la primera evaluación de prueba.
7. Para cambiar una pregunta de una lista usada, usa **Clonar y editar en nueva versión**. Quita o añade un ítem en la copia y actívala. Comprueba que las evaluaciones nuevas usan esa versión y los cortes existentes conservan la anterior. Activar una lista para el uso local no cambia su revisión documental.
8. Cuando termines, usa **Archivar** en el menú de la ficha o de la familia de laboratorio. Verifica que desaparece del catálogo público y de las listas para evaluaciones nuevas, mientras los cortes anteriores siguen consultables. Puedes usar **Restaurar** para volver a mostrarla.

### Cuentas y permisos

- **Restablecer contraseña:** crea una cuenta de laboratorio, inicia sesión con ella y, en otro perfil de navegador, restablécela desde **Cuentas y roles**. Al volver a consultar, la sesión anterior debe perder acceso. La contraseña antigua deja de servir y la nueva permite entrar.
- **Desactivar y reactivar:** edita la cuenta de laboratorio y desmarca **Cuenta activa**. Verifica que ya no puede iniciar sesión. Reactívala y comprueba que vuelve a entrar con la contraseña vigente.
- **Permisos:** comprueba que una cuenta evaluadora o consultora no ve **Administración** y que la cuenta consultora no ofrece **Nueva organización**. Si quieres verificar la protección de la API en una terminal sin sesión, ejecuta `curl.exe -i http://localhost:8081/api/admin/library`. Espera **401**.
- **Recuperar el administrador de prueba:** si olvidaste su contraseña, usa el correo o identificador con el que realmente se creó. El comando pide la contraseña nueva dos veces:

  ```powershell
  docker compose -p iso29110_prueba_cero exec app dart run bin/reset_admin_password.dart /data/datos.sqlite admin@ejemplo.com
  ```

## 9. Caso de control para comprobar el cálculo y NA

Usa la ficha `DEMO-01` y una organización de laboratorio; la lista del Perfil Básico oficial sigue separada. En la consola de listas, usa **Entrega** como apartado, **Evaluador** como rol responsable y **Ejercicio de laboratorio, elaboración propia** como fuente de cada pregunta. El escenario es una entrega local dentro de la oficina y sin un despliegue remoto contratado.

| Ítem | Pregunta | Evidencia esperada | Resultado que se va a probar |
|---|---|---|---|
| A-01 | ¿La entrega local tiene acta firmada? | Acta con fecha y firma | **C**, con el PDF ficticio del acta. Parámetro específico de C: «El acta identifica el entregable, la fecha y la persona que acepta». |
| A-02 | ¿Se documentaron la instalación y la verificación? | Guía de instalación y registro de verificación | **P**. Observación: «Existe la guía, falta el registro de verificación». |
| A-03 | ¿El equipo registró los incidentes detectados en la entrega? | Registro de incidentes | **NC**. Observación: «Se detectó un incidente y no se registró». |
| A-04 | ¿Se verificó el despliegue remoto contratado? | Registro de verificación remota | **NA**. Justificación: «La entrega fue local y el alcance acordado excluye el despliegue remoto». |

1. Activa la lista y crea una evaluación con el administrador. Abre A-01 y comprueba que al elegir C aparece su criterio específico.
2. Antes de completar A-04, deja la pregunta pendiente. Con C, P y NC guardados, el tablero de esa evaluación debe mostrar **37,5 %** y **1 pendiente**. Prueba guardar NA sin justificación y comprueba que se rechaza.
3. Guarda A-04 con la justificación. El resultado es `(1 + 0,5) ÷ (4 − 1) × 100 = 50,0 %`, **En progreso**, con **0 pendientes** y **2 brechas**.
4. Revisa **Adjuntar archivo** y **Añadir enlace** después de guardar una respuesta. Si exportas CSV o Excel, verifica que A-01 incluye su criterio específico y A-04 su motivo de no aplicación.

## 10. Cierre de la presentación

Puedes cerrar con esta explicación: «Partimos de la ficha pública del Perfil Básico. El administrador definió el equipo de la organización. El cliente entregó el alcance y cada integrante evaluó sus preguntas con un rol explícito y evidencias. El tablero convirtió las brechas en acciones de mejora. Al finalizar, el cliente pudo consultar el mismo corte y descargar el reporte».

Para registrar la prueba, anota **fecha, organización, cuenta, paso, resultado esperado, resultado observado y evidencia**. Las capturas más útiles son la ficha pública, la asignación de roles, el formulario de respuesta, el tablero, el corte visible al cliente y un reporte exportado. Si solo vas a mostrar una parte en directo, usa los apartados 2, 5, 6 y 7, con las cuentas y la organización ya preparadas.

### Si un paso no coincide con lo esperado

| Síntoma | Qué revisar |
|---|---|
| La página no abre en 8081 | Verifica que Docker esté iniciado y que `docker compose -p iso29110_prueba_cero ps` muestre el puerto 8081. Si acabas de arrancarlo, el servidor puede tardar unos segundos en responder. |
| El administrador inicial ya existe | Revisa que la terminal esté operando sobre el proyecto Docker de prueba. Si ya creaste esa cuenta y olvidaste la contraseña, usa el comando de recuperación del apartado 8. |
| No aparece la organización o falta un rol | Confirma la cuenta activa, la organización seleccionada y la asignación guardada en **Roles del Perfil Básico**. Vuelve a iniciar sesión si cambiaste el rol de la cuenta. |
| Una pregunta no ofrece edición o no aparece | Comprueba si el corte está finalizado, si hay un filtro activo o si el borrador está limitado a los roles de la cuenta. Revisa también quién está permitido en esa pregunta. |
| El cliente no encuentra el corte | Comprueba que tiene **CL** en la organización y que GP, LT o el administrador confirmó **Finalizar evaluación**. Luego recarga o vuelve a abrir **Evaluaciones**. |
| Una ficha o lista recién creada no aparece | Vuelve a la biblioteca desde Administración. Comprueba si archivaste la familia o la ficha y si activaste la versión de la lista. Usa **Ctrl + F5** si el navegador conserva una versión anterior. |
| El porcentaje no coincide con el ejemplo | Verifica qué versión abriste, cuántos ítems quedan pendientes y cuáles están en NA. El tablero de organización y el corte individual responden a alcances distintos. |

### Pruebas automatizadas de apoyo

Si tienes Dart y Flutter instalados, puedes ejecutar las suites desde PowerShell. Estas pruebas usan datos de prueba propios y no necesitan que prepares las cuentas de la demostración.

```powershell
Push-Location server
dart test
Pop-Location

Push-Location app
flutter test
Pop-Location
```

Las pruebas automatizadas complementan el recorrido manual. Para presentar un resultado, registra las pruebas que ejecutaste y lo que observaste en esa versión.

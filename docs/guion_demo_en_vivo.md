# Guion de exposición de 20 minutos · Guía ISO/IEC 29110

**Duración: 20 minutos, incluidos los cambios de cuenta y las descargas.** Sigue los pasos con el cronómetro. **Digo** contiene las frases que puedes usar, **Hago** indica los clics y **Qué debo ver** indica cómo comprobar el resultado. Deja abiertos los [campos para copiar](#6-campos-listos-para-copiar) y el [PDF de evidencias del paso 5](../output/pdf/evidencias-mesa-ayuda-espe.pdf).

## 1. Primero entiendo qué estoy presentando

Nuestra aplicación tiene dos usos. **Consultar** significa buscar una ficha de ISO/IEC 29110, leer su resumen y abrir la publicación oficial. **Evaluar** significa responder preguntas sobre cómo trabajó un equipo, guardar las pruebas y revisar el resultado.

Durante toda la exposición uso el mismo ejemplo. **Mesa de Ayuda ESPE Demo** es un equipo ficticio de cuatro personas que prepara un prototipo para registrar solicitudes de soporte. Jerson, como cliente, pidió tres cosas: registrar una solicitud, asignarla a una persona y consultar su estado. La aplicación que estoy presentando sirve para **evaluar cómo trabajó ese equipo**.

| Palabra de la app | Qué significa en mi ejemplo |
|---|---|
| **Parte** | Un documento de la familia ISO/IEC 29110. Voy a usar **29110-5-1-2**, la guía del **Perfil Básico** de software. |
| **Ficha** | La página de nuestra Biblioteca que resume esa parte, muestra la edición y lleva a la fuente oficial. |
| **Organización** | El espacio donde encuentro el equipo, su enunciado, sus evaluaciones y su tablero. Voy a elegir **Mesa de Ayuda ESPE Demo**. |
| **Enunciado** | El encargo. Dice qué pidió Jerson, qué se entrega y hasta dónde llega el trabajo. |
| **Lista de verificación** | Las preguntas con las que revisamos cómo trabajó el equipo. La del Perfil Básico de esta demo tiene **47**. |
| **Evidencia** | Un archivo o enlace que respalda una respuesta. Por ejemplo, el PDF que muestra que Ariel revisó el alcance. |
| **Brecha** | Algo que falta hacer o completar. En el tablero aparecen las respuestas **Parcial** y **No cumple**. |
| **Borrador y corte finalizado** | El borrador es la evaluación abierta en la que el equipo sigue trabajando. «Corte finalizado» es el registro que queda guardado cuando el equipo cierra esa evaluación. |

**Mi hilo para acordarme:** encuentro la ficha → identifico al equipo → leo lo que pidió el cliente → respondo y adjunto evidencia → veo lo que falta → finalizo → el cliente consulta y descarga.

## 2. Qué hace cada módulo que piden los requisitos

Esta tabla me sirve para aprender el sistema y para responder si el ingeniero me pide que enumere los módulos. En vivo los explico mientras los voy abriendo.

| Módulo | Qué permite hacer | Qué voy a señalar |
|---|---|---|
| **M1 · Biblioteca** | Buscar por texto o código, filtrar por categoría y explorar el mapa de la familia. | Busco el Perfil Básico y enseño dónde se encuentra en el catálogo. |
| **M2 · Ficha** | Ver la edición, el propósito, a quién va dirigida, el resumen y las relaciones disponibles. | Abro la ficha de **29110-5-1-2** y enseño el índice de sus 47 preguntas. |
| **M3 · Acceso** | Consultar la publicación oficial y ver el tipo de acceso informado en la ficha. | Abro el enlace de la edición que aparece en pantalla. |
| **M4 · Evaluaciones** | Elegir la organización, consultar el enunciado, iniciar o continuar una evaluación, responder preguntas y adjuntar evidencia. | Jerson muestra el enunciado; Ariel y Alexander guardan dos respuestas en el mismo borrador. |
| **M5 · Tablero** | Mostrar el porcentaje, el estado, la distribución de respuestas, los aportes por rol, las brechas y el historial. | Leidy busca la brecha de Alexander y señala su acción de mejora. |
| **M6 · Reportes** | Descargar el detalle de una evaluación en PDF, Excel o CSV, y un PDF consolidado desde el tablero. | Jerson abre el corte finalizado y descarga su PDF. |
| **M7 · Administración** | Gestionar fichas, listas, cuentas y funciones del equipo. | Muestro quién tiene acceso y quién responde cada tipo de pregunta. |

Los módulos se corresponden con los [requisitos del proyecto](requisitos.md).

## 3. Preparo la demo antes de compartir la pantalla

1. Abro la [aplicación de demostración](http://127.0.0.1:8082/) y dejo visible la **Biblioteca**. Si la app está detenida, uso el [arranque con Docker](guia_demo_precargada.md#iniciar-la-demo-de-la-exposicion). Para practicar el guion, uso [una copia de ensayo](guia_demo_precargada.md#crear-una-copia-de-ensayo-aislada).
2. Descargo el [PDF de evidencias del ejercicio](../output/pdf/evidencias-mesa-ayuda-espe.pdf) en una carpeta fácil de encontrar y dejo abierta la página 1 para mostrar el registro de revisión técnica. Es el archivo que subo con Ariel. El PDF del enunciado de Jerson ya está cargado en la aplicación.
3. Compruebo el estado inicial con **Leidy → Evaluaciones → Mesa de Ayuda ESPE Demo → Ver tablero**. Debo ver **3,2 %**. Si ya ensayé y cambié las respuestas, puedo [arrancar otra copia con los datos originales](guia_demo_precargada.md#arranque-y-reinicio-para-otro-ensayo). Vuelvo a la Biblioteca y cierro sesión antes de exponer.

### Cuentas en el orden en que voy a usarlas

La contraseña de prueba de todas estas cuentas es **`EspeDemo-29110!`**.

| Orden | Cuenta | Correo | Qué haré con ella |
|---|---|---|---|
| 1 | **Administrador** | `admin.demo@ejemplo.com` | Mostrar las cuentas y las funciones asignadas. |
| 2 | **Jerson · CL** | `jerson.demo@ejemplo.com` | Mostrar el encargo del cliente y el PDF del enunciado. |
| 3 | **Ariel · LT y AN** | `ariel.demo@ejemplo.com` | Usar **LT** para responder BAS-21 y adjuntar la evidencia. |
| 4 | **Alexander · DIS, PR y ET** | `alexander.demo@ejemplo.com` | Usar **PR** para responder BAS-22 y registrar una mejora. |
| 5 | **Leidy · GP** | `leidy.demo@ejemplo.com` | Revisar el tablero completo y cerrar el borrador. |
| 6 | **Jerson · CL** | `jerson.demo@ejemplo.com` | Abrir la evaluación recién cerrada y descargar el reporte. |

**Cada vez que cambio de cuenta:** vuelvo con la flecha de la app hasta **Biblioteca**, pulso **Cerrar sesión**, luego **Iniciar sesión**, escribo el correo y la contraseña y pulso **Ingresar**. En pantalla angosta, algunos botones aparecen como iconos. Para ver su nombre, dejo el cursor encima.

## 4. Guion de la exposición en vivo

### Paso 1 · 00:00–02:00 · Presento el caso y abro la Biblioteca

**Digo**

> «Buenos días, ingeniero. Voy a mostrar nuestra aplicación para consultar ISO/IEC 29110 y revisar, mediante preguntas, cómo trabajó un equipo. El ejemplo es una mesa de ayuda. El cliente quiere registrar solicitudes, asignarlas y consultar su estado. Voy a mostrar cómo el equipo evalúa ese trabajo, adjunta pruebas y entrega un resultado que el cliente puede consultar».

> «La familia ISO/IEC 29110 se dirige a entidades muy pequeñas. Para este caso usamos el Perfil Básico de software. Un equipo de cuatro personas entrega un prototipo, así que podemos explicar cómo organizó el encargo y cómo realizó el trabajo técnico. Esas dos partes corresponden a Gestión del Proyecto e Implementación de Software».

**Hago**

1. En la pantalla de inicio muestro que puedo buscar en la **Biblioteca** con la sesión cerrada.
2. Abro **Mapa de la familia**. Señalo que las partes están agrupadas por tema y vuelvo a la Biblioteca.
3. En el buscador escribo `29110-5-1-2` y pulso **Abrir ficha** en el resultado del **Perfil Básico**.

**Qué debo ver:** la ficha del Perfil Básico de software. Este paso demuestra cómo encontrar una parte. Todavía estoy consultando información.

### Paso 2 · 02:00–04:00 · Distingo la ficha, la fuente oficial y las preguntas

**Hago**

1. En la ficha señalo el código **29110-5-1-2**, la edición **2025** y el acceso **Gratuito** que indica la aplicación.
2. Pulso el botón que lleva a la fuente oficial y muestro la página de publicación. Regreso a la ficha.
3. Pulso **Consultar estructura de la lista**. Leo **47 preguntas en total** y señalo un apartado, como **Requisitos** o **Diseño**. Cierro el cuadro.

**Digo**

> «Estoy en la ficha de nuestra biblioteca. Aquí veo un resumen de la parte y, desde el botón de acceso, puedo abrir su publicación oficial. El cuadro de estructura me muestra cuántas preguntas preparó la aplicación y cómo las agrupó. Para leer una pregunta completa y contestarla voy a Evaluaciones».

> «La parte 4-1 especifica los perfiles y la guía 5-1-2 explica cómo aplicar el Perfil Básico en la gestión y la implementación. Usamos preguntas académicas propias para poder revisar prácticas concretas y pedir evidencias. En cada pregunta se puede ver qué se espera como prueba, qué roles participan y cuál es la referencia de la lista. Los códigos BAS identifican preguntas de la herramienta y el contraste completo de las 47 preguntas sigue pendiente».

[Publicación oficial de ISO/IEC 29110-5-1-2:2025](https://www.iso.org/standard/82669.html) · [Relación con la Tabla 7 de la asignatura](catalogo/trazabilidad_tabla7.md)

**Qué debo ver:** el total y los números por apartado. Si otra ficha muestra una edición anterior, un reemplazo o una enmienda, cada enlace lleva al documento o proyecto que indica su etiqueta.

### Paso 3 · 04:00–06:30 · Como administrador, explico cómo se prepara al equipo

**Hago**

1. Inicio sesión como **Administrador**. En la Biblioteca pulso el icono **Administración**.
2. Abro **Cuentas y roles**. Señalo un **Evaluador**, por ejemplo Ariel, y un **Consultor**, Jerson.
3. Vuelvo a **Administración → Roles del Perfil Básico**. En **Organización**, elijo **Mesa de Ayuda ESPE Demo**. En **Cuenta**, selecciono a Ariel y señalo **LT** y **AN**. Selecciono a Jerson y muestro **CL**.

**Digo**

> «Una cuenta me dice qué puede hacer alguien en la aplicación. Una función del equipo me dice en qué puede participar esa persona dentro de esta organización. Ariel puede evaluar y aquí tiene asignadas las funciones de líder técnico y analista. Jerson entra como consultor y tiene la función de cliente. Leidy coordina el proyecto; Alexander aporta como diseñador, programador y miembro del equipo de trabajo».

> «El catálogo se puede consultar sin cuenta porque está pensado para orientar. Para trabajar con una evaluación necesitamos identificar a la persona y a su equipo. El servidor comprueba ese permiso antes de guardar cada aporte. Así conservamos quién respondió y desde qué función del proyecto. Las preguntas también tienen versión. Si actualizamos los criterios, podemos usar la nueva versión en evaluaciones nuevas y conservar el contexto de las anteriores».

**Si quiero ampliar Administración sin editar datos**, regreso al menú principal y señalo estas opciones.

| Opción que muestro | Qué digo que hace |
|---|---|
| **Cuentas y roles** | «Aquí creo y edito cuentas, las activo o desactivo y puedo restablecer su contraseña». |
| **Roles del Perfil Básico** | «Aquí asigno las funciones a cada persona dentro de la organización seleccionada». |
| **Normas, apartados e ítems** | «Aquí gestiono las preguntas. Si la lista cambia, puedo guardar otra versión y activarla para evaluaciones nuevas. Los cortes previos conservan su versión». |
| **Familias y fichas públicas** | «Aquí se publican, editan, archivan y restauran las fichas que se muestran al público». |

Si me piden enseñar el formulario para crear un equipo, vuelvo a **Evaluaciones → Nueva organización** y muestro los tres campos: nombre, número de personas y perfil objetivo. Para este recorrido el equipo ya tiene nombre **Mesa de Ayuda ESPE Demo**, **4 personas** y perfil **Básico**. Pulso **Cancelar** y sigo con la organización que trae la demo.

### Paso 4 · 06:30–08:30 · Como Jerson, muestro qué pidió el cliente

**Hago**

1. Cambio a **Jerson**, pulso **Evaluaciones** y, en **Organización activa**, elijo **Mesa de Ayuda ESPE Demo**.
2. Pulso **Enunciado del trabajo**. Muestro el título **Prototipo de mesa de ayuda para la ESPE**, el campo **Alcance y entregables** y el botón **Descargar PDF del enunciado**.
3. Regreso y señalo la evaluación **Finalizada** que ya existe como referencia. Jerson ve ese corte. El borrador todavía lo está trabajando el equipo.

**Digo**

> «Jerson entró con la cuenta del cliente. El enunciado es el encargo. Podemos leer qué pidió, qué se va a entregar y qué trabajo se acordó. En este caso la entrega se prueba en una instalación local. Ahora usaré ese encargo para entender las preguntas que contesta el equipo».

> «Esto se relaciona con Gestión del Proyecto porque las tareas y la entrega deben partir del trabajo acordado. Si más adelante surge una función nueva, puedo volver a este documento para identificar si formaba parte del alcance. En la evaluación anterior, BAS-01 registra el alcance como una práctica comprobada. El PDF del enunciado conserva el encargo completo».

**Qué debo ver:** un enunciado guardado con su PDF y **una evaluación finalizada** en la pantalla de Jerson. Si me preguntan cómo se registra el enunciado, señalo los campos **Título**, **Alcance y entregables** y el botón **Guardar enunciado**.

### Paso 5 · 08:30–12:00 · Como Ariel, respondo una pregunta y guardo la evidencia

**Hago**

1. Cambio a **Ariel** y abro **Evaluaciones**. Elijo **Mesa de Ayuda ESPE Demo** y, en **Buscar una norma**, escribo `29110-5-1-2`.
2. Pulso **Continuar**. Ese botón abre la evaluación que el equipo ya está trabajando. **Iniciar** sirve cuando voy a crear una evaluación nueva.
3. Abro **Parámetros de evaluación** para enseñar cómo se interpreta cada respuesta. Luego localizo **BAS-21**. Puedo usar el selector **Rol del Perfil Básico** y elegir **LT** para encontrarla. La pregunta es si el equipo técnico revisó el alcance antes de implementar.
4. En BAS-21 pulso **Cumple** y relleno el cuadro.

   | Campo | Texto o valor que uso |
   |---|---|
   | Rol que evalúa esta pregunta | **LT · Líder técnico** |
   | Resultado | **Cumple (C)** |
   | Responsable de la práctica | `Ariel Llumiquinga` |
   | Observación | `El equipo técnico revisó el alcance del prototipo antes de implementar.` |

5. Dejo la fecha que aparece si estoy registrando la práctica hoy. Dejo vacíos **Acción de mejora** y **Enlace de evidencia HTTP(S)**. Pulso **Guardar respuesta** para que la pregunta quede registrada.
6. En la misma pregunta abro **Archivos de evidencia → Seleccionar archivo** y elijo [evidencias-mesa-ayuda-espe.pdf](../output/pdf/evidencias-mesa-ayuda-espe.pdf). Escribo `Página 1. Registro de revisión técnica del alcance` en **Descripción de la evidencia** y pulso **Guardar archivo**.
7. Espero el mensaje **Archivo guardado** y señalo el PDF en la lista. Pulso **Cerrar** y vuelvo a abrir **Archivos de evidencia**. Uso **Descargar evidencia** para mostrar la página 1. En ese cuadro también puedo señalar el espacio para guardar un enlace con descripción.

**Digo**

> «Esta pregunta se refiere a una tarea concreta: revisar lo que pidió el cliente antes de programar. En este ejemplo Ariel hizo la revisión como líder técnico. Por eso marco Cumple y adjunto la página que la documenta. El rol indica desde qué función aporta Ariel. El responsable indica quién se hizo cargo de esa práctica».

> «La revisión del alcance ayuda a iniciar la implementación con una referencia común. En la página 1 se ven las funciones revisadas. También aparece una regla de cierre pendiente. Esa regla corresponde al detalle de requisitos, que el equipo lleva por separado en BAS-23 como Parcial. Una práctica puede estar comprobada mientras otra todavía requiere trabajo. El archivo queda ligado a BAS-21 para que quien consulte el corte pueda saber exactamente qué respuesta respalda».

**Qué debo ver:** la respuesta **Cumple**, el rol **LT**, el nombre de Ariel y el PDF en esa misma pregunta. El enunciado explica el encargo completo. Este PDF sirve como prueba de una respuesta específica.

### Paso 6 · 12:00–14:00 · Como Alexander, registro una brecha y su acción

**Hago**

1. Cambio a **Alexander**. Entro en **Evaluaciones**, elijo el mismo equipo, busco la misma parte y pulso **Continuar**.
2. Localizo **BAS-22**. La pregunta es si está preparado el entorno de desarrollo. Pulso **No cumple** y lleno el cuadro.

   | Campo | Texto o valor que uso |
   |---|---|
   | Rol que evalúa esta pregunta | **PR · Programador** |
   | Resultado | **No cumple (NC)** |
   | Responsable de la práctica | `Alexander Ñacato` |
   | Observación | `Todavía falta una guía para que otra persona pueda instalar y preparar el entorno de desarrollo.` |
   | Acción de mejora | `Escribir los pasos de instalación y probarlos en el equipo de Ariel.` |

3. Pulso **Guardar respuesta**. Si quiero enseñar una validación, primero intento guardar dejando vacía la **Observación**. La aplicación la pide para **No cumple**. Después escribo el texto y guardo.

**Digo**

> «Sigo en el mismo borrador con otra cuenta. Ahora respondo como programador. En este ejemplo falta una guía para que otro integrante pueda instalar y preparar el entorno. La observación dice qué falta hoy. La acción de mejora dice qué vamos a hacer para resolverlo. Leidy podrá localizar esa acción desde el tablero».

> «Preparar el entorno respalda el inicio de la implementación. En un equipo pequeño, poder repetir la instalación permite que otra persona ejecute y compruebe el trabajo. Voy a guardar la brecha con un criterio verificable: que Ariel pueda preparar el entorno siguiendo la guía».

**Qué debo ver:** **BAS-22** queda en **No cumple** y muestra la acción registrada. Alexander puede aportar en sus preguntas. Leidy, con GP, puede revisar el borrador completo y cerrarlo.

### Paso 7 · 14:00–16:30 · Como Leidy, explico el tablero y su cálculo

**Hago**

1. Cambio a **Leidy** y voy a **Evaluaciones → Mesa de Ayuda ESPE Demo → Ver tablero**.
2. Muestro el porcentaje y el estado **En inicio**. Bajo a la distribución de resultados y señalo cuántas respuestas hay de cada tipo.
3. En **Brechas y acciones**, abro el filtro **Valor** y elijo **NC**. Señalo **BAS-22**, a Alexander y la acción de escribir y probar la guía de instalación.
4. Si hay tiempo, muestro **Cumplimiento por rol del Perfil Básico** y el **Historial de cortes finalizados**. Los aportes por rol muestran las respuestas que se registraron con esa función. El historial conserva los cortes que el equipo ya cerró.

**Digo**

> «El tablero resume las respuestas guardadas. Con las dos que añadimos en vivo, tenemos cuatro respuestas: dos Cumple, una Parcial y una No cumple. Eso da dos puntos y medio sobre 47 preguntas aplicables, aproximadamente 5,3 %. Las 43 preguntas que faltan todavía cuentan en el cálculo. En la lista de brechas puedo localizar las dos prácticas que requieren seguimiento y leer qué propone el equipo para mejorarlas».

> «Un No aplica justificado sale del total porque corresponde a una práctica fuera del alcance. Una pregunta pendiente sigue en el total porque todavía queda por revisar. La fórmula y los estados son decisiones de nuestra autoevaluación académica. La relación con Gestión del Proyecto está en el seguimiento: detectamos una desviación, identificamos a un responsable y registramos la acción que podemos revisar en el siguiente corte».

**Qué debo ver**, si empecé con el borrador original y guardé solo BAS-21 y BAS-22.

| Momento | Cumple | Parcial | No cumple | Pendientes | Brechas | Resultado |
|---|---:|---:|---:|---:|---:|---:|
| Antes de la demo, con dos respuestas cargadas | 1 | 1 | 0 | 45 | 1 | **3,2 %** |
| Después de guardar BAS-21 y BAS-22 | 2 | 1 | 1 | 43 | 2 | **5,3 %** |

Si el ingeniero pregunta por qué marcar **No cumple** no subió el porcentaje, respondo: «Esa pregunta aporta cero puntos y ya estaba en el total mientras seguía pendiente. Lo que cambia es que ahora sabemos qué problema encontramos y qué acción vamos a tomar».

### Paso 8 · 16:30–18:00 · Como Leidy, cierro esta revisión

**Hago**

1. Regreso a **Evaluaciones**, abro **Continuar** en la misma lista y pulso **Finalizar evaluación**.
2. Leo el aviso. Me dice cuántas preguntas siguen pendientes y si hay respuestas Cumple sin evidencia. Para demostrar el cierre, pulso **Confirmar finalización**.
3. Vuelvo al historial y verifico que el corte pasó de **En curso** a **Finalizada**.

**Digo**

> «Cerrar conserva las respuestas que ya tenemos y las deja disponibles para consulta. Este es un corte de práctica y el aviso deja claro que todavía hay preguntas pendientes. Si el equipo vuelve a evaluar después de hacer las mejoras, puede iniciar otro corte y comparar los resultados».

> «Conviene distinguir dos decisiones del caso. Aquí cierro la revisión que contiene el trabajo registrado. La aceptación del prototipo es otra decisión del cliente y requiere sus propias pruebas y su acta. En el corte de referencia se puede ver esa práctica en BAS-44, que está en Parcial».

**Qué debo ver:** la evaluación aparece finalizada. Al volver a abrirla puedo consultar sus respuestas y evidencias.

### Paso 9 · 18:00–20:00 · Vuelvo como Jerson y entrego el reporte

**Hago**

1. Cambio a **Jerson**. Abro **Evaluaciones → Mesa de Ayuda ESPE Demo**.
2. En la tabla aparecen **dos evaluaciones finalizadas**. Abro la que acabo de cerrar, con **5,3 %**. La anterior, precargada como referencia, tiene **9,6 %**.
3. Muestro **BAS-21 → Archivos de evidencia**. Luego pulso **Descargar reporte → PDF** y abro el archivo. Señalo la organización, la evaluación y una respuesta. En el mismo menú puedo enseñar que existen **Excel (XLSX)** y **CSV**.
4. Si me piden el resumen de toda la organización, regreso a **Ver tablero** y señalo **Descargar reporte consolidado PDF**. Este reporte reúne los resultados que puede consultar la cuenta.

**Digo**

> «Al principio Jerson veía un corte anterior. Después del cierre ya puede abrir el que acabamos de preparar. Aquí están las respuestas, sus evidencias y el reporte. El PDF sirve para compartir el resultado. Excel y CSV permiten revisar los datos como una tabla».

> «La aplicación usa Flutter Web para las pantallas, un servicio Dart para comprobar permisos y aplicar las reglas, y SQLite para conservar los datos. Por eso, al cambiar de cuenta durante la demostración, cada persona recuperó la misma evaluación con los permisos de su función. El reporte sale de las respuestas guardadas en el corte que elegimos».

**Cierro**

> «En resumen, partí de la Biblioteca, elegí la lista del Perfil Básico y revisé el encargo del cliente. Ariel y Alexander guardaron respuestas en la misma evaluación. Leidy vio las brechas y cerró el corte. Jerson pudo consultar y descargar lo que el equipo registró. Ese es el flujo que une todos los módulos».

## 5. Respuestas rápidas si el ingeniero me pregunta

| Si me pregunta… | Respondo… |
|---|---|
| ¿Qué significan las opciones de respuesta? | **Cumple** aporta 1 punto. **Parcial** aporta 0,5 cuando se comprobó una parte. **No cumple** aporta 0 cuando la pregunta sí corresponde al trabajo y falta cumplirla. **No aplica** se justifica y se quita del total de preguntas aplicables. |
| ¿Qué diferencia hay entre No aplica y pendiente? | Pendiente significa que el equipo todavía debe revisar la pregunta y sigue contando en el total. No aplica significa que la práctica queda fuera del alcance por un motivo que se registra. |
| ¿Qué es una brecha? | Una práctica que quedó Parcial o No cumple. La observación explica el problema y la acción de mejora dice cómo lo vamos a atender. |
| ¿Dónde se ponen los criterios de cada pregunta? | La lista tiene parámetros generales. En Administración se pueden añadir criterios específicos para una pregunta dentro de una versión de la lista. |
| ¿Por qué Jerson y Leidy pueden ver porcentajes distintos? | El tablero usa el corte más reciente que puede ver cada cuenta, por parte. Leidy puede ver el borrador. Jerson, como cliente de este equipo, puede consultar los cortes finalizados. |
| ¿Qué ocurre si se cambia la lista? | El administrador puede clonar, editar y activar otra versión. Un corte existente conserva la versión de las preguntas con la que empezó. |
| ¿Qué pasa si alguien pierde su contraseña? | El administrador entra a Cuentas y roles y usa Restablecer contraseña. La cuenta vuelve a entrar con su nueva clave. |
| ¿La app certifica al equipo? | La aplicación entrega un resultado de autoevaluación académica basado en lo registrado. Con eso el equipo puede explicar el avance y las mejoras pendientes. |

## 6. Campos listos para copiar

| Pantalla o campo | Valor |
|---|---|
| Biblioteca y Buscar una norma | `29110-5-1-2` |
| Organización activa | **Mesa de Ayuda ESPE Demo** |
| Contraseña de las cuentas de prueba | `EspeDemo-29110!` |
| Administrador | `admin.demo@ejemplo.com` |
| Jerson | `jerson.demo@ejemplo.com` |
| Ariel | `ariel.demo@ejemplo.com` |
| Alexander | `alexander.demo@ejemplo.com` |
| Leidy | `leidy.demo@ejemplo.com` |

**Ariel · BAS-21**. Elige **LT · Líder técnico** y **Cumple (C)**. Conserva la fecha del formulario. Deja vacíos **Acción de mejora** y **Enlace de evidencia HTTP(S)**.

| Campo | Copia este valor |
|---|---|
| Responsable de la práctica | `Ariel Llumiquinga` |
| Observación | `El equipo técnico revisó el alcance del prototipo antes de implementar.` |
| Descripción de la evidencia | `Página 1. Registro de revisión técnica del alcance` |
| Archivo | [evidencias-mesa-ayuda-espe.pdf](../output/pdf/evidencias-mesa-ayuda-espe.pdf) |

**Alexander · BAS-22**. Elige **PR · Programador** y **No cumple (NC)**. Conserva la fecha del formulario y deja vacío el enlace.

| Campo | Copia este valor |
|---|---|
| Responsable de la práctica | `Alexander Ñacato` |
| Observación de la brecha | `Todavía falta una guía para que otra persona pueda instalar y preparar el entorno de desarrollo.` |
| Acción de mejora | `Escribir los pasos de instalación y probarlos en el equipo de Ariel.` |

**Leidy**. En el tablero, elige **Valor → NC** para mostrar BAS-22. En el borrador confirma **Finalizar evaluación**. **Jerson** abre el nuevo corte de **5,3 %**, muestra el PDF de BAS-21 y descarga el reporte en **PDF**.

Si me piden llenar el enunciado o crear una organización desde cero, los datos están en la [ficha de práctica por rol](datos_demo_equipo.md). Si ya cerré el corte durante el ensayo, uso la [guía para preparar otra copia](guia_demo_precargada.md#arranque-y-reinicio-para-otro-ensayo).

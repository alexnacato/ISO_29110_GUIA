# Mi guion para exponer la aplicación en vivo

**Duración sugerida: 12 a 15 minutos.** Primero explico qué hace el sistema y para qué sirve cada apartado. Luego lo demuestro con un solo proyecto y con las cuentas del equipo. En el recorrido, **Hago** indica dónde hacer clic y **Digo** contiene las frases que puedo usar.

## Parte 1. Así explico el sistema antes de tocar los botones

> «Buenos días, ingeniero. Nuestra aplicación es una guía interactiva de ISO/IEC 29110. Tiene una biblioteca para consultar las partes de la familia y una sección donde un equipo puede revisar cómo hizo su trabajo. El equipo responde preguntas y adjunta archivos que respaldan lo que registró. Con esas respuestas, la aplicación calcula un resultado, muestra lo que falta y genera un reporte que el cliente puede consultar después del cierre».

### Qué hace cada apartado

| Apartado del sistema | Para qué sirve | Cómo se lo explico al ingeniero |
|---|---|---|
| **M1 · Biblioteca y mapa** | Permite buscar fichas por texto o código. El mapa las agrupa para navegar por la familia. | «Empiezo aquí para encontrar la parte que quiero consultar. Puedo escribir su código o buscarla desde el mapa». |
| **M2 · Ficha** | Resume una parte. Muestra el título, la edición, su propósito y a quién va dirigida. | «La ficha me explica de qué trata esta parte. Si abro la estructura de la lista, veo cuántas preguntas tiene cada apartado». |
| **M3 · Acceso al documento** | Abre la fuente oficial e indica el tipo de acceso de la edición publicada. | «Desde aquí puedo ir al sitio de ISO para consultar la publicación. En la ficha puedo ver si su acceso es gratuito o de pago». |
| **M4 · Evaluaciones** | Reúne el equipo, el enunciado del cliente y la lista de preguntas. Cada integrante responde las preguntas que le corresponden y puede adjuntar sus evidencias. | «Aquí elijo el equipo y la lista. El cliente deja escrito qué trabajo pidió. Luego el equipo contesta las preguntas y guarda sus respuestas en una evaluación compartida». |
| **M5 · Tablero** | Calcula el porcentaje, muestra el estado y reúne las brechas, las acciones de mejora y el historial. | «Aquí veo cuánto se ha comprobado. Si encuentro una respuesta Parcial o No cumple, puedo ver qué faltó, quién figura como responsable y qué acción se propuso». |
| **M6 · Reportes** | Descarga una evaluación en PDF, Excel o CSV. El tablero también permite descargar un PDF consolidado de la organización. | «Puedo llevarme un archivo con el resultado y las respuestas del corte que estoy consultando». |
| **M7 · Administración** | Gestiona cuentas, funciones del equipo, fichas públicas y versiones de las listas. | «Aquí preparo quién participa y con qué permisos. También puedo actualizar las preguntas creando otra versión, para que las evaluaciones anteriores conserven la lista con la que se hicieron». |

Los nombres M1 a M7 vienen de los [requisitos del proyecto](requisitos.md). Puedo explicarlos de corrido y luego mostrar cómo se conectan con un caso realista.

### Las palabras que necesito entender para presentar

- **Organización.** Es el espacio donde está el equipo que se evalúa. En la demo se llama **Mesa de Ayuda ESPE Demo**.
- **Enunciado.** Es lo que el cliente pidió que se haga y se entregue. Sirve para saber qué queda dentro del trabajo.
- **Lista y evidencia.** La lista contiene las preguntas. Una evidencia es el archivo o enlace que respalda una respuesta. Por ejemplo, si marco que el equipo revisó el alcance, puedo subir el registro de esa revisión.
- **Brecha.** Es algo que falta hacer o completar. En el tablero aparece cuando una respuesta quedó en **Parcial** o **No cumple**.
- **Borrador y corte finalizado.** El borrador es la evaluación abierta donde el equipo sigue guardando respuestas. Al finalizar, guardo el resultado tal como quedó. Jerson lo puede consultar y descargar.

**Frase para pasar a la demo**

> «Ahora voy a hacer el recorrido completo con el mismo proyecto. Voy a cambiar de cuenta para mostrar qué hace cada persona y cómo sus acciones quedan reflejadas en una sola evaluación».

## Parte 2. Demostración en vivo con Mesa de Ayuda ESPE

## Antes de compartir mi pantalla

- Abro la [aplicación de demostración](http://127.0.0.1:8082/) y dejo la Biblioteca visible, con la sesión cerrada.
- Descargo el [PDF de evidencias](../output/pdf/evidencias-mesa-ayuda-espe.pdf) a una carpeta fácil de encontrar. Lo voy a subir durante la exposición.
- Tengo las cuentas de la tabla a mano. Todas usan la clave de prueba **`EspeDemo-29110!`**.

| Orden | Cuenta | Correo | Qué voy a mostrar con esta cuenta |
|---|---|---|---|
| 1 | Administrador | `admin.demo@ejemplo.com` | Reviso las cuentas y las funciones asignadas a la organización. |
| 2 | Jerson | `jerson.demo@ejemplo.com` | **CL · Cliente.** Muestro el trabajo que pidió y el PDF del enunciado. |
| 3 | Ariel | `ariel.demo@ejemplo.com` | **LT · Líder técnico** y **AN · Analista.** Para la pregunta BAS-21 elijo LT y adjunto una evidencia. |
| 4 | Alexander | `alexander.demo@ejemplo.com` | **DIS · Diseñador**, **PR · Programador** y **ET · Equipo de trabajo.** Para la pregunta BAS-22 elijo PR y registro una mejora. |
| 5 | Leidy | `leidy.demo@ejemplo.com` | **GP · Gestora del proyecto.** Reviso el tablero y cierro la evaluación. |
| 6 | Jerson, para mostrar el resultado | `jerson.demo@ejemplo.com` | Como cliente, abro el corte que acaba de cerrarse y descargo el reporte. |

Los tres integrantes que responden tienen una cuenta de tipo **Evaluador**. Jerson tiene una cuenta de tipo **Consultor** y cumple la función **CL** dentro de esta organización. La cuenta da el permiso general y la función asignada indica en qué preguntas puede participar cada integrante.

Para cambiar de cuenta en el mismo navegador, uso la flecha de la aplicación hasta regresar a **Biblioteca** y pulso el icono **Cerrar sesión** de la esquina superior. Luego pulso **Iniciar sesión** e ingreso con la siguiente cuenta.

**Cómo sé que estoy listo.** Con Leidy, en **Evaluaciones → Mesa de Ayuda ESPE Demo**, la lista `29110-5-1-2` debe ofrecer **Continuar** y su tablero debe mostrar **3,2 %**. Ese es el punto de partida de este guion. Si ya completé el borrador en el ensayo, preparo otra copia de la demostración con su propio puerto desde la [guía de arranque](guia_demo_precargada.md#arranque-y-reinicio-para-otro-ensayo).

### 1. Biblioteca, mapa, ficha y acceso

**Digo**:

> «Para esta demostración, somos cuatro personas preparando un prototipo de mesa de ayuda para la ESPE. El prototipo permitiría registrar una solicitud de soporte, asignar un responsable y consultar su estado. Con nuestra aplicación voy a evaluar cómo trabaja ese equipo. Empiezo en la Biblioteca, con el Perfil Básico».

**Hago**:

1. Desde la **Biblioteca** puedo usar **Mapa de la familia** para mostrar dónde están agrupadas las fichas. Regreso y escribo `29110-5-1-2` en el buscador.
2. Pulso **Abrir ficha**. Señalo la edición y el tipo de acceso. Abro el enlace de la publicación y luego regreso a la ficha.
3. Pulso **Consultar estructura de la lista**. Señalo el total de **47 preguntas** y los apartados. Pulso **Cerrar**.

**Digo**:

> «Esta ficha resume la parte del Perfil Básico y enlaza el documento de ISO. Dentro de la aplicación tenemos una lista de preguntas para revisar el trabajo del equipo. Aquí veo el índice de esa lista: me dice cuántas preguntas hay y cómo están agrupadas. Las respuestas las voy a guardar en Evaluaciones».

### 2. Administrador · Muestro quién puede hacer cada cosa

**Hago**:

1. Inicio sesión como **Administrador**. Desde la Biblioteca pulso el icono **Administración**.
2. Abro **Cuentas y roles**. Señalo los nombres del equipo y el permiso de cuenta **Evaluador** o **Consultor**.
3. Regreso a **Administración → Roles del Perfil Básico**. Selecciono **Mesa de Ayuda ESPE Demo** y muestro las funciones asignadas. Puedo elegir a Alexander y después a Jerson para mostrar los dos casos.

**Digo**:

> «La cuenta permite entrar al sistema. Después, para esta organización, asigno la función de cada persona. Leidy gestiona el proyecto. Ariel es líder técnico y analista. Alexander aporta en diseño, programación e integración. Jerson es el cliente: puede registrar lo que pidió y consultar las evaluaciones finalizadas».

Si el ingeniero pregunta dónde se crea el equipo, muestro **Evaluaciones → Nueva organización**. Ahí se ingresa el nombre, el número de personas y el perfil objetivo. El equipo de esta exposición ya está creado con el nombre **Mesa de Ayuda ESPE Demo**.

Si pregunta qué más hay en Administración, vuelvo a su pantalla principal. En **Normas, apartados e ítems** se gestionan las listas de preguntas. En **Familias y fichas públicas** se administran las fichas que aparecen en la Biblioteca. Puedo abrir las opciones para mostrarlas y regresar al recorrido.

### 3. Jerson · Muestro el trabajo que pidió el cliente

**Hago**:

1. Cambio a **Jerson** y entro a **Evaluaciones**. En **Organización activa** elijo **Mesa de Ayuda ESPE Demo**.
2. Pulso **Enunciado del trabajo**. Señalo el título y el alcance. Pulso **Descargar PDF del enunciado** si voy a mostrar el archivo.
3. Regreso al historial y muestro que Jerson ve **un corte finalizado**. El borrador que trabaja el equipo aparecerá en su historial cuando se cierre.

**Digo**:

> «Ahora entré con la cuenta del cliente. El enunciado es lo que el cliente pidió. En el ejemplo solicitó registrar solicitudes, asignar un responsable y consultar el estado. El equipo usa este alcance para saber qué debe revisar. Jerson puede consultar los resultados que el equipo ya cerró».

### 4. Ariel · Guardo un Cumple con evidencia

**Hago**:

1. Cambio a **Ariel**. Voy a **Evaluaciones → Mesa de Ayuda ESPE Demo**, busco `29110-5-1-2` y pulso **Continuar**.
2. Localizo **BAS-21**, que pregunta si el equipo técnico revisó el alcance antes de implementar. Si cuesta encontrarla, uso el buscador del navegador con **Ctrl + F → BAS-21** o el filtro de rol **LT** en la lista.
3. En esa pregunta pulso **Cumple** y completo el cuadro.

   | Campo | Qué pongo |
   |---|---|
   | Rol que evalúa esta pregunta | **LT · Líder técnico** |
   | Resultado | **Cumple (C)** |
   | Responsable de la práctica | **Ariel Llumiquinga** |
   | Observación | El equipo técnico revisó el alcance del prototipo antes de implementar. |

4. Pulso **Guardar respuesta**. En la misma pregunta abro **Archivos de evidencia**, escribo `Página 1. Registro de revisión técnica del alcance`, pulso **Adjuntar archivo** y elijo el PDF que descargué. Cuando aparezca en la lista, puedo descargarlo para mostrar que se guardó.

**Digo**:

> «Aquí voy a responder una sola pregunta para mostrar el procedimiento. Ariel entra como líder técnico, marca Cumple y escribe quién se responsabilizó de la práctica. El PDF que adjunto contiene el registro de esa revisión. Así puedo volver después y ver en qué se basó la respuesta».

### 5. Alexander · Registro un No cumple y propongo una mejora

**Hago**:

1. Cambio a **Alexander**. En la misma organización y lista pulso **Continuar**. Busco **BAS-22**, sobre la preparación del entorno de desarrollo.
2. Pulso **No cumple** y guardo estos datos.

   | Campo | Qué pongo |
   |---|---|
   | Rol que evalúa esta pregunta | **PR · Programador** |
   | Resultado | **No cumple (NC)** |
   | Responsable de la práctica | **Alexander Ñacato** |
   | Observación | Todavía falta una guía para que otra persona pueda instalar y preparar el entorno de desarrollo. |
   | Acción de mejora | Escribir los pasos de instalación y probarlos en el equipo de Ariel. |

**Digo**:

> «Ahora entro con otra cuenta y continúo la misma evaluación. Aquí encontré algo que falta: otra persona todavía no puede preparar el entorno siguiendo una guía. Dejo escrito qué falta y propongo una acción concreta. Esa acción aparecerá en el tablero».

### 6. Leidy · Reviso el tablero y finalizo

**Hago**:

1. Cambio a **Leidy**. Entro en **Evaluaciones**, elijo **Mesa de Ayuda ESPE Demo** y pulso **Ver tablero**.
2. Muestro el porcentaje. Si partí del borrador inicial y guardé solo BAS-21 y BAS-22 como indica el guion, debo ver **5,3 %**, **43 preguntas pendientes** y **2 brechas**.
3. En **Brechas y acciones**, filtro por **NC** para encontrar **BAS-22** y señalo la acción de mejora que escribí.
4. Regreso a la lista, pulso **Continuar → Finalizar evaluación**, leo el aviso y pulso **Confirmar finalización**.

**Digo**:

> «El tablero reúne las respuestas del equipo. En este ejercicio contestamos cuatro de las 47 preguntas. Tenemos dos Cumple, un Parcial y un No cumple. Eso da dos puntos y medio sobre 47, aproximadamente 5,3 %. El porcentaje es bajo porque todavía quedan 43 preguntas por responder. Aquí veo también las dos brechas. Voy a cerrar este corte de demostración para que Jerson pueda consultarlo».

### 7. Jerson · Consulto el resultado y descargo el informe

**Hago**:

1. Cambio a **Jerson** y vuelvo a **Evaluaciones → Mesa de Ayuda ESPE Demo**.
2. Muestro que ahora hay **dos cortes finalizados**. Abro el que acabo de cerrar, con el resultado de **5,3 %**.
3. Abro **BAS-21** y muestro la evidencia guardada. En **Descargar reporte**, elijo **PDF** y abro el archivo. Señalo el nombre de la organización, la parte evaluada y una respuesta. En el mismo menú también puedo elegir **Excel (XLSX)** o **CSV**.

**Digo**:

> «Al inicio Jerson veía un solo corte. Ahora aparece el que acabamos de cerrar. Puede leer las respuestas, descargar los archivos y obtener un informe de ese corte. Así queda registrado lo que el equipo comprobó y qué acciones propuso».

**Cierro con esta frase**:

> «Empecé desde la Biblioteca, identifiqué la lista que quería usar y mostré el trabajo que pidió el cliente. Después dos integrantes guardaron respuestas en la misma evaluación. El tablero reunió los resultados y, al cerrar, el cliente pudo consultar y descargar el informe».

### Tarjeta para tener al lado de la pantalla

1. **Biblioteca:** busco la ficha y enseño las 47 preguntas por apartados.
2. **Administrador:** muestro las cuentas y asignaciones de Mesa de Ayuda.
3. **Jerson:** muestro lo que pidió y el PDF del enunciado.
4. **Ariel:** BAS-21, **LT**, **Cumple**, subo el PDF de evidencias.
5. **Alexander:** BAS-22, **PR**, **No cumple**, escribo la acción de mejora.
6. **Leidy:** tablero, **5,3 %**, dos brechas, **Finalizar evaluación**.
7. **Jerson:** abro el nuevo corte y descargo el PDF.

Si tengo pocos minutos, muestro el mapa y la ficha juntos, enseño una sola pantalla de Administración y abro solo el reporte PDF. Si tengo más tiempo, puedo explicar los cuatro tipos de respuesta, mostrar cómo se clona una lista desde Administración o comparar el informe con la respuesta y su archivo.

## Preguntas que me puede hacer el ingeniero

| Si me pregunta… | Puedo responder… |
|---|---|
| ¿Qué es una organización? | Es el espacio que reúne al equipo, el trabajo que pidió el cliente y sus evaluaciones. Aquí se llama Mesa de Ayuda ESPE Demo. |
| ¿Qué diferencia hay entre una ficha y una lista? | La ficha explica el tema y enlaza la publicación de ISO. La lista contiene las preguntas que usamos para revisar ese trabajo. |
| ¿Qué es una evidencia? | Es el respaldo de una respuesta. En BAS-21 mostramos el PDF del registro de revisión. |
| ¿Qué diferencia hay entre Parcial, No cumple y No aplica? | Parcial significa que una parte está hecha. No cumple significa que la práctica aplica y falta cumplirla. No aplica significa que la práctica queda fuera del alcance y se explica por qué. |
| ¿Qué ocurre si cambio las preguntas de una lista? | Desde Administración puedo clonar la lista y activar otra versión. Las evaluaciones ya guardadas conservan la versión que usaron. |
| ¿Ese porcentaje certifica el proyecto? | Es el resultado de una autoevaluación académica con las preguntas y evidencias registradas. Sirve para ver el avance y decidir qué mejorar. |

Si el ingeniero quiere revisar los demás botones de Administración o repetir todas las respuestas, tengo a mano la [guía de la demostración](guia_demo_precargada.md) y los [datos completos por rol](datos_demo_equipo.md).

# Guion de exposición: ISO-Guía 29110

**Duración solicitada:** 30 minutos, incluidos 3 minutos de preguntas. **Equipo:** Leidy Saraguro, Ariel Llumiquinga, Alexander Ñacato y Jerson Llumiquinga. Ensayen con cronómetro: los tiempos son objetivos, no una duración ya comprobada.

> **Atención:** la tabla 9 de la guía ESPE pide una presentación y demostración en vivo de **10 minutos por equipo**. Este documento prepara los 30 minutos solicitados; confirmen si el docente cambió el tiempo. Al final hay una versión de 10 minutos.

## Distribución

| Tiempo | Responsable | Actividad | Apoyo |
|---|---|---|---|
| 0:00–2:00 | Leidy | Problema, objetivo y alcance | Diapositivas 1–2 |
| 2:00–4:00 | Ariel | Familia, Perfil Básico y fuentes | Diapositiva 3 |
| 4:00–5:00 | Alexander | Arquitectura y acceso | Diapositiva 5 |
| 5:00–9:00 | Jerson | Biblioteca, acceso y organización | Aplicación |
| 9:00–13:00 | Leidy | Lista, respuestas y evidencia | Aplicación |
| 13:00–17:00 | Ariel | Fórmula, interpretación y acción | Diapositiva 4 y aplicación |
| 17:00–21:00 | Alexander | Estados, filtros y casos especiales | Aplicación |
| 21:00–24:00 | Jerson | Tablero y reporte | Aplicación |
| 24:00–27:00 | Leidy y Alexander | Administración, evidencias, pruebas y cierre | Aplicación y diapositiva 7 |
| 27:00–30:00 | Todos | Preguntas | Aplicación disponible |

**Prioridad:** la aplicación ocupa aproximadamente 19 minutos, del minuto 5 al 24. En el bloque final se muestra administración y se conecta con los entregables. Todos deben conocer el recorrido completo, aunque cada uno tenga una parte principal.

## Preparación del equipo

1. Arranquen Docker y la aplicación con anticipación siguiendo `docs/DOCKER_COMPOSE.md`. Comprueben el acceso desde el navegador donde expondrán, la conexión a internet y que los datos persistan. Si no tienen internet, no prometan abrir el enlace externo en vivo.
2. Preparen una cuenta con el rol necesario, una organización de prueba claramente identificada, una evaluación de ejemplo y archivos pequeños de prueba para evidencia. No muestren contraseñas ni datos personales; el ingreso inicial de su instalación depende de su configuración.
3. Ensayen crear o abrir una evaluación y comprueben los nombres reales de los botones. Si una función no aparece por permisos, accedan con el rol correspondiente. No borren ni modifiquen datos reales durante el ensayo.
4. Preparen capturas propias, un PDF o CSV ya generado y la documentación del proyecto como respaldo. Si los muestran por un fallo, expliquen que son una captura o un reporte previo, sin decir que la demostración está funcionando en vivo.
5. Decidan quién comparte pantalla y quién maneja ratón y teclado en cada bloque. El cambio de expositor puede hacerse sin cambiar de computador. Mantengan la presentación lista para volver al ejemplo de la fórmula.

## 0:00–2:00 · Leidy — Problema y propósito

**Mostrar:** diapositivas 1 y 2.

**Decir:** «Buenos días, ingeniero y compañeros. Somos Leidy Saraguro, Ariel Llumiquinga, Alexander Ñacato y Jerson Llumiquinga. Presentamos ISO-Guía 29110, una aplicación web de consulta y autoevaluación para entidades muy pequeñas.

»La dificultad que abordamos es que la familia ISO/IEC 29110 tiene varios documentos con propósitos distintos. Una organización necesita saber qué consultar, registrar cómo se encuentra y tener evidencias de sus respuestas. Nuestro sistema reúne ese recorrido: biblioteca de normas, listas, evidencias, resultados y seguimiento de mejoras.

»Nuestro objetivo es apoyar una autoevaluación académica. El porcentaje representa las respuestas a las preguntas disponibles en el sistema; no es una certificación ni reemplaza una evaluación oficial. Primero explicaremos la familia y después dedicaremos la mayor parte del tiempo a la aplicación».

**Transición:** «Ariel explicará la norma y cómo identificamos las fuentes».

## 2:00–4:00 · Ariel — Familia ISO/IEC 29110

**Mostrar:** diapositiva 3; si ya está abierta, enseñar después la ficha 5-1-2 en la biblioteca.

**Decir:** «ISO/IEC 29110 se dirige a entidades muy pequeñas, llamadas VSE. La familia incluye documentos que cumplen funciones diferentes: introducción y conceptos, perfiles, evaluación y guías de ingeniería. Nuestra actividad pide trabajar las partes indicadas en la guía.

»El Perfil Básico se relaciona con la gestión del proyecto y la implementación de software. Para nuestro ejemplo usamos la guía 5-1-2. En la aplicación distinguimos el resumen redactado por el equipo, el enlace a la fuente oficial y la lista de preguntas: no son lo mismo.

»Para cada ficha consultamos las fuentes identificadas en el proyecto. Algunos documentos tienen acceso restringido, por lo que no afirmamos haber comprobado el texto completo cuando no lo hemos tenido. Las listas son una herramienta académica; sus estados de revisión y limitaciones se pueden consultar en la documentación».

**Transición:** «Alexander mostrará brevemente cómo se conectan la interfaz y los datos».

## 4:00–5:00 · Alexander — Arquitectura y seguridad de acceso

**Mostrar:** diapositiva 5.

**Decir:** «La interfaz se ejecuta en el navegador con Flutter Web. Envía solicitudes a un servicio desarrollado en Dart con Shelf; el servicio gestiona acceso, datos, cálculo y reportes. SQLite guarda la información del sistema.

»La biblioteca informativa es pública. Para trabajar con organizaciones y evaluaciones se inicia sesión con una cuenta autorizada. Según el rol, hay distintas opciones disponibles. Así se separa la consulta de la información de la modificación de datos».

**Transición:** «Ahora Jerson recorrerá la aplicación desde el punto de vista de una organización».

## 5:00–9:00 · Jerson — Biblioteca, cuenta y organización

**Acciones:** entrar a la biblioteca sin sesión; buscar una parte por código; abrir su ficha; señalar propósito, versión, fuente y tipo de acceso. Abrir el enlace oficial si hay conexión. Iniciar sesión sin mostrar la contraseña; abrir o crear la organización de demostración; mostrar los datos visibles y abrir sus evaluaciones.

**Decir:** «La primera pantalla permite explorar la biblioteca sin registrarse. Busco una parte por su código y abro su ficha. Aquí se resume para qué sirve, con qué perfiles se relaciona y dónde consultar la fuente. Si el documento completo es de pago, mostramos esa condición y remitimos a la página oficial; no redistribuimos el texto protegido.

»Para guardar evaluaciones necesito una sesión. Ingreso con una cuenta y selecciono la organización de ejemplo. La organización permite agrupar sus evaluaciones y consultar después sus resultados. Los datos que ven son de prueba, no corresponden a una empresa real».

**Preguntas para orientar la demostración:** ¿qué cambia entre la consulta pública y la parte autenticada?, ¿cuál es la fuente de la ficha?, ¿qué organización está seleccionada?

**Transición:** «Leidy mostrará cómo se responde y se respalda una evaluación».

## 9:00–13:00 · Leidy — Lista, respuestas y evidencia

**Acciones:** abrir una evaluación disponible o crear una nueva; mostrar norma y preguntas; responder al menos una pregunta con C, otra con P y otra con NC; mostrar NA si corresponde; agregar una observación y adjuntar un archivo o enlace de prueba; guardar y volver a abrir la respuesta para comprobarla. Si existe una evaluación preparada, señalar dónde se identifica.

**Decir:** «Cada lista contiene preguntas para revisar un tema de la parte seleccionada. Respondemos Cumple cuando el requisito de la pregunta está satisfecho y podemos respaldarlo; Parcial cuando existe avance incompleto; No cumple cuando no se satisface; y No aplica cuando el elemento no corresponde al contexto y se justifica.

»Una respuesta pendiente todavía no equivale a No cumple: significa que aún no se ha registrado una decisión. Aquí agregamos una observación y una evidencia que permite entender por qué respondimos así. La evidencia puede ser un enlace o un archivo. Voy a guardar y abrir de nuevo para comprobar que la información permanece.

»Por ejemplo, si se pregunta por un plan, no basta con decir que existe: debemos vincular el plan pertinente y comprobar que efectivamente respalde la pregunta. La calidad de la respuesta depende de lo que revise el evaluador».

**Transición:** «Ariel explicará cómo esas respuestas se convierten en un porcentaje y en una mejora».

## 13:00–17:00 · Ariel — Fórmula y acciones de mejora

**Mostrar:** diapositiva 4 durante la explicación; volver a la evaluación y mostrar el resultado real que aparezca.

**Decir:** «La guía establece cuatro respuestas y esta fórmula: cumplimiento igual a C más 0,5 por P, dividido para el total menos NA, multiplicado por 100. C es el número de Cumple; P, de Parcial; T, el total de preguntas; y NA, las que no aplican. No cumple aporta cero al numerador.

»En un ejemplo didáctico de cinco preguntas tenemos dos Cumple, una Parcial, una No cumple y una No aplica. El numerador es 2 más 0,5: 2,5. El denominador es 5 menos 1: 4. El resultado es 2,5 entre 4, por 100, es decir, 62,5 %. Una Parcial y una No cumple son dos brechas que merecen atención.

»Este ejemplo sirve para explicar la cuenta y no afirma que la lista real tenga cinco preguntas. En la pantalla mostraremos el total y porcentaje que el sistema calcule para la evaluación que guardamos. Una pregunta pendiente sigue contando en el denominador y aporta cero hasta responderla. El avance de respuestas no es lo mismo que el porcentaje de cumplimiento».

**Acciones:** volver a una respuesta parcial o no cumple; registrar una acción de mejora y responsable de prueba si la pantalla lo permite; guardar y señalar dónde se consulta. Explicar que una acción debe indicar qué se hará para cerrar la brecha.

**Transición:** «Alexander explicará los estados y los casos que requieren cuidado».

## 17:00–21:00 · Alexander — Estados y casos especiales

**Acciones:** mostrar el porcentaje y estado reales; filtrar pendientes y respuestas por mejorar. Mostrar una evaluación de prueba preparada si quieren ilustrar falta de evidencia; no alterar datos reales.

**Decir:** «El estado resume el resultado. En este sistema, menos de 40 % corresponde a En inicio; desde 40 % hasta menos de 80 %, En progreso; y desde 80 % hasta menos de 100 %, Casi conforme. Conforme exige el 100 % y evidencia en cada respuesta Cumple. Sin respuestas evaluadas se muestra No iniciado; si todo es No aplica, no hay porcentaje porque no se puede dividir para cero.

»Por eso un 100 % numérico sin evidencia suficiente no debe presentarse como Conforme. También distinguimos un cero sin iniciar de un cero después de responder No cumple. Los filtros ayudan a localizar preguntas pendientes y brechas para priorizar el trabajo.

»Estas reglas de estado son decisiones de la aplicación; no debemos confundirlas con una certificación emitida por ISO».

## 21:00–24:00 · Jerson — Tablero, promedio y reporte

**Acciones:** abrir el tablero de la organización; señalar resultados por parte, brechas y acciones; exportar un reporte PDF o CSV y comprobar que el archivo descargado coincide con los datos visibles. Si está disponible, enseñar también el reporte consolidado.

**Decir:** «En el tablero pasamos de respuestas individuales a una visión de seguimiento. Aquí identificamos las partes evaluadas y las brechas que necesitan acciones. El porcentaje de una parte se calcula con su lista; el promedio de la organización reúne las evaluaciones más recientes incluidas por parte y da el mismo peso a cada una.

»Por ejemplo, si las únicas dos partes incluidas tienen 62,5 % y 80 %, el promedio simple es 71,25 %. No estamos uniendo todas las preguntas en una sola lista, y este ejemplo no sustituye los datos reales que aparecen en pantalla.

»Ahora genero el reporte. Al abrirlo revisamos que el nombre de la organización, las respuestas y el resultado correspondan a la evaluación guardada. Si la descarga falla, mostraremos el reporte de respaldo e indicaremos que fue generado antes».

## 24:00–27:00 · Leidy y Alexander — Administración, evidencias y cierre

**Alexander, mostrar:** con el rol adecuado, la zona de administración y las opciones de usuarios y contenido que realmente estén disponibles. Explicar sin modificar cuentas ni normas reales durante la exposición.

**Alexander, decir:** «La administración permite gestionar las opciones autorizadas según el rol. Esta separación evita presentar funciones administrativas a cualquier visitante. Podemos revisar aquí las opciones de cuentas y contenido disponibles en esta versión».

**Leidy, mostrar:** repositorio y carpeta de evidencias o documentos que realmente existan: enunciado, plan, actas, requisitos, diseño, pruebas, manuales y reporte de ejemplo.

**Leidy, decir:** «La guía también pide que apliquemos el Perfil Básico a nuestro propio proyecto. Por eso relacionamos los productos de gestión y de implementación con el software y sus pruebas. Mostramos los documentos y resultados que efectivamente están disponibles, sin afirmar una aceptación o prueba que no hayamos realizado.

»En conclusión, el recorrido va de consultar una norma a registrar respuestas y evidencias, interpretar resultados y proponer mejoras. Nuestro trabajo es académico: los resultados dependen de las listas y de las evidencias, y no constituyen una certificación».

## 27:00–30:00 · Preguntas — Todos

Leidy atiende gestión, documentación y evidencias; Ariel, familia, fuentes y listas; Alexander, arquitectura, permisos y cálculo; Jerson, recorrido, tablero y reportes. Si la pregunta cruza temas, pueden complementarse. Si no conocen una respuesta, indiquen qué necesitarían consultar.

1. **¿Cómo hicieron las preguntas de normas gratuitas y de pago?** «Consultamos fuentes públicas y legales disponibles, fichas oficiales, vistas previas y documentación que el equipo pudo revisar. Redactamos preguntas propias y documentamos fuente y estado de revisión. Una ficha comercial por sí sola no demuestra cobertura de todas las tareas; cuando falta el texto aplicable, no afirmamos contraste completo».
2. **¿Por qué Parcial vale 0,5?** «Es la ponderación de la fórmula de la actividad; expresa medio punto por respuesta parcial, no una calificación oficial de ISO».
3. **¿Qué ocurre con una pregunta pendiente?** «Sigue en el denominador y aporta cero hasta registrarse una respuesta. Se muestra como pendiente, no como No cumple».
4. **¿Qué pasa si todo es NA?** «No hay ítems aplicables, así que el sistema no divide para cero y no presenta un porcentaje».
5. **¿Por qué puede haber 100 % sin estado Conforme?** «Porque el estado Conforme requiere además evidencia para cada Cumple».
6. **¿Es una certificación ISO?** «No. Es una autoevaluación académica. Una certificación o evaluación formal requiere su propio proceso y participantes competentes».
7. **¿Cómo se calcula el promedio del tablero?** «Es el promedio simple de los porcentajes disponibles de las evaluaciones más recientes incluidas por parte; no pondera según la cantidad de preguntas».
8. **¿Qué hace la evidencia?** «Permite justificar una respuesta y facilita su revisión. Un archivo adjunto por sí solo no garantiza que la evidencia sea pertinente».
9. **¿Cómo aseguran trazabilidad?** «Relacionamos cada pregunta con su parte y, donde se ha documentado, con el apartado y la fuente; las respuestas y evidencias se guardan en su evaluación. Para el proyecto, vinculamos requisitos, diseño, código y pruebas en la documentación disponible».
10. **¿Todo está verificado?** «Presentamos lo comprobado y sus resultados reales. Las pruebas automáticas no sustituyen una prueba completa en otro equipo, la aceptación del cliente ni el contraste de textos a los que no se tuvo acceso».

## Si solo les dan 10 minutos

| Tiempo | Responsable | Contenido |
|---|---|---|
| 0:00–1:00 | Leidy | Problema, objetivo y alcance. |
| 1:00–2:00 | Ariel | Familia, Perfil Básico y fuente. |
| 2:00–2:40 | Alexander | Arquitectura y acceso. |
| 2:40–4:30 | Jerson | Biblioteca, fuente y organización. |
| 4:30–6:15 | Leidy | Lista, respuesta y evidencia. |
| 6:15–7:45 | Ariel | Fórmula y ejemplo de 62,5 %. |
| 7:45–9:00 | Alexander y Jerson | Estado, tablero y reporte. |
| 9:00–10:00 | Leidy y equipo | Evidencias del proyecto, límites y cierre. |

## Relación con la rúbrica y fuentes

La tabla 10 de la guía asigna: biblioteca y fichas 20 %, acceso a documentos 10 %, listas y evidencias 20 %, estado y tablero 15 %, reportes y administración 10 %, calidad técnica 10 %, evidencias ISO/IEC 29110 10 % y presentación 5 %. La demostración muestra cada tema sin convertir esta distribución en una afirmación de cumplimiento.

La tabla 9 pide repositorio, sistema funcional, informe técnico, carpeta de evidencias del Perfil Básico, manuales, reporte de ejemplo y demostración. Ténganlos preparados y verifiquen sus versiones antes de presentar.

Fuentes de preparación: guía de actividad ESPE, secciones 6 a 10 y tablas 7, 9 y 10; `docs/requisitos.md`, `docs/trazabilidad.md`, `docs/catalogo/seleccion_listas_evaluacion.md`, `docs/DOCKER_COMPOSE.md`, `server/lib/score.dart`; [ficha ISO 29110-5-1-2](https://www.iso.org/standard/82669.html) y [ficha ISO 29110-3-1](https://www.iso.org/standard/71951.html). La documentación del proyecto y el comportamiento de la versión que se presente son las referencias para el ensayo.

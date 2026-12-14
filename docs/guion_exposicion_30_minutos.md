# Guion de exposición — ISO-Guía 29110

**Duración preparada:** 30 minutos. **Integrantes:** Leidy Saraguro, Ariel Llumiquinga, Alexander Ñacato y Jerson Llumiquinga. La duración de cada bloque es una meta para el ensayo, no una medición ya realizada.

> **Antes de presentar:** la guía de la actividad, en la Tabla 9, indica una presentación y demostración de **10 minutos por equipo**. Este guion responde a la petición de preparar 30 minutos. Confirmen si el docente cambió el tiempo; al final se propone una versión de 10 minutos.

## Reparto y cronograma

| Tiempo | Responsable | Tema | Apoyo |
|---|---|---|
| 0:00–2:00 | Leidy | Problema, objetivo y alcance | Diapositivas 1 y 2 |
| 2:00–4:00 | Ariel | Familia ISO/IEC 29110 y Perfil Básico | Diapositiva 3 |
| 4:00–6:00 | Ariel | Fórmula y ejemplo | Diapositiva 4 |
| 6:00–7:00 | Alexander | Arquitectura y flujo de información | Diapositiva 5 |
| 7:00–12:00 | Jerson | Catálogo, fuente, acceso y organización | Aplicación |
| 12:00–17:00 | Ariel | Lista y respuestas; evidencia y acción de mejora | Aplicación |
| 17:00–21:00 | Alexander | Estados, pendientes y casos especiales | Aplicación |
| 21:00–25:00 | Jerson | Tablero, brechas y reporte | Aplicación y CSV |
| 25:00–28:00 | Leidy | Gestión del proyecto, pruebas y límites | Evidencias y resultados |
| 28:00–30:00 | Todos | Cierre y preguntas | Diapositiva final |

**Prioridad:** aproximadamente 7 minutos de diapositivas iniciales, 18 minutos dentro del aplicativo y 5 minutos para verificación, cierre y preguntas. Las secciones siguientes están agrupadas por tema: sigan el cronograma de esta tabla para el orden real.

## Preparación del escenario

Antes del ensayo, inicien la aplicación y confirmen que la sesión, la organización de ejemplo y las listas están disponibles. No muestren contraseñas. Si usan Docker, comprueben que el motor esté iniciado y que el equipo pueda acceder a `http://localhost:8080`. La primera construcción puede necesitar conexión y tiempo de descarga.

Creen una organización de prueba claramente identificada. Para explicar la fórmula sin depender de que una evaluación real tenga exactamente cinco ítems, usen el **ejemplo didáctico de la sección 5** en una diapositiva. La demostración en vivo debe mostrar el porcentaje real que calcule la lista seleccionada, que puede tener una cantidad diferente de preguntas. Preparen también capturas o una copia del reporte por si falla el servicio, explicando cuándo se obtuvieron.

## 1. Problema, objetivo y alcance — Leidy (0:00–2:00)

**Mostrar:** portada y una diapositiva con necesidad, objetivo y producto.

**Guion sugerido:**

> Buenos días, ingeniero y compañeros. Somos el equipo de ISO-Guía 29110. Nuestro proyecto busca ayudar a una entidad pequeña a encontrar información de la familia ISO/IEC 29110 y a organizar una autoevaluación con evidencias.
>
> El problema que abordamos es que las partes de la familia cumplen propósitos diferentes: unas ayudan a comprender conceptos, otras describen perfiles y guías, y otras se relacionan con evaluación. Para una persona que recién empieza puede ser difícil saber qué documento consultar y cómo seguir sus resultados.
>
> La aplicación reúne un catálogo, fichas y enlaces oficiales. También permite crear organizaciones, responder listas, guardar evidencias y visualizar resultados. Nuestro alcance es académico: el resultado describe las preguntas disponibles y **no es una certificación**.

Explicar brevemente los módulos: biblioteca y mapa; ficha de una parte; evaluación; tablero; reporte y administración. No afirmar que se ha demostrado cumplimiento total de las normas: las listas actuales están identificadas como preliminares.

**Transición:** «Ariel explicará cómo se organiza la familia y por qué elegimos el Perfil Básico para el ejemplo».

## 2. Familia ISO/IEC 29110 — Ariel (2:00–4:00)

**Mostrar:** mapa de la familia y ficha 5-1-2.

**Guion sugerido:**

> ISO/IEC 29110 está orientada a entidades muy pequeñas, conocidas como VSE. La familia contiene documentos con fines distintos. Nuestra guía académica pide presentar 14 partes y un enlace oficial para cada una.
>
> La parte 1-1 ayuda a comprender el contexto general. La 4-1 contiene la especificación del Perfil Básico de software. La 5-1-2 ofrece orientaciones de gestión e ingeniería para ese perfil. Nos interesa especialmente porque relaciona la gestión del proyecto con la implementación del software.
>
> En la aplicación distinguimos la ficha informativa, la fuente original y la lista de autoevaluación. La ficha es un resumen del proyecto; el enlace lleva al catálogo oficial. La lista contiene preguntas elaboradas para la actividad y su estado preliminar indica que todavía falta contrastarlas tarea por tarea con los textos completos aplicables.

**Mostrar:** navegar al mapa, elegir 5-1-2, señalar edición y botón de fuente. Si la fuente no abre o no hay conexión, explicar el enlace sin afirmar que se descargó la norma.

**Fuente verificable:** [ISO/IEC 29110-5-1-2:2025](https://www.iso.org/standard/82669.html), [ISO/IEC 29110-4-1:2018](https://www.iso.org/standard/67223.html).

## 3. Arquitectura y flujo de información — Alexander (6:00–7:00)

**Mostrar:** diagrama de tres bloques.

```text
Navegador / Flutter Web
        ↓ solicitudes HTTP
Servicio Dart + Shelf: sesiones, permisos, cálculo y reportes
        ↓ lectura y escritura
SQLite: usuarios, organizaciones, listas, respuestas y evidencias
```

**Guion sugerido:**

> La interfaz se ejecuta en el navegador con Flutter Web. El servicio procesa las solicitudes, comprueba la sesión y los permisos, calcula resultados y consulta la base de datos SQLite. Las respuestas y las evidencias pertenecen a una evaluación y a una versión concreta de la lista.
>
> Cuando se crea una nueva versión de una lista, las evaluaciones anteriores conservan la versión que usaron. Para iniciar una evaluación se ofrece la versión disponible más reciente. Esto permite consultar el historial sin cambiar respuestas antiguas.
>
> El catálogo informativo puede explorarse sin iniciar sesión. Para consultar o modificar organizaciones y evaluaciones se requiere una cuenta con permisos. El administrador tiene herramientas adicionales. La instalación actual usa almacenamiento local; no debemos presentarla como una base de datos distribuida o un despliegue en la nube que no se haya realizado.

**Transición:** «Jerson mostrará el recorrido desde la perspectiva de una organización».

## 4. Demostración del recorrido — Jerson y Ariel (7:00–17:00)

**Mostrar y narrar sin acelerar:**

1. **Biblioteca:** buscar una parte por código o usar el filtro de categoría. Abrir la ficha y señalar su fuente y estado.
2. **Acceso:** elegir Evaluaciones y, si no hay sesión, mostrar la ventana de inicio. No revelar la contraseña.
3. **Organización:** seleccionar la organización de prueba o crear una con nombre, número de personas y perfil objetivo.
4. **Lista:** iniciar o continuar una evaluación disponible. Explicar que la pantalla indica si es preliminar.
5. **Respuesta:** seleccionar un valor, mostrar dónde se agregan responsable, observación, enlace o archivo y acción de mejora. Guardar datos de prueba reales.

**Guion sugerido:**

> Aquí se puede consultar la biblioteca sin cuenta. Para guardar una evaluación necesito iniciar sesión. Selecciono la organización y la lista; si existe una evaluación en curso para esa versión, puedo continuarla.
>
> Cada pregunta se responde con Cumple, Parcial, No cumple o No aplica. Una respuesta aún no registrada aparece como pendiente. El sistema muestra el avance y permite filtrar las preguntas sin responder o las que necesitan mejora. La evidencia puede ser un enlace o un archivo guardado en la aplicación.

**Importante:** la demostración debe reflejar los datos que aparecen realmente en pantalla. No afirmar que una lista es exhaustiva ni inventar resultados o aceptación de un cliente.

### Secuencia para ocupar el tiempo en el aplicativo

| Tiempo | Acción y explicación |
|---|---|
| 7:00–9:00 | Jerson busca una norma por código, muestra el filtro por categoría y abre una ficha. Explica su propósito y la fuente enlazada. |
| 9:00–12:00 | Jerson muestra el acceso, selecciona o crea la organización de ejemplo y abre una evaluación. Explica qué queda guardado. |
| 12:00–15:00 | Ariel responde ejemplos C, P, NC y NA. Después de cada respuesta, señala qué cambia en el numerador o el denominador. El total de la lista real debe tomarse de la pantalla. |
| 15:00–17:00 | Ariel agrega evidencia y una acción de mejora de prueba. Explica qué documento respalda la respuesta y quién es responsable. |
| 17:00–19:00 | Alexander usa los filtros de pendientes y por mejorar; distingue avance de respuestas y porcentaje de cumplimiento. |
| 19:00–21:00 | Alexander explica los estados y los casos de evidencia faltante o todo NA con una diapositiva o escenario preparado, sin cambiar datos reales. |
| 21:00–23:00 | Jerson abre el tablero, explica el promedio y localiza una brecha con su acción de mejora. |
| 23:00–25:00 | Jerson exporta el CSV y comprueba una respuesta y el porcentaje contra la pantalla. |

## 5. Fórmula de cumplimiento — Ariel (4:00–6:00; retomar en la demostración)

**Mostrar la fórmula:**

```text
Cumplimiento (%) = [(C + 0,5 × P) / (T − NA)] × 100
```

| Símbolo | Significado | Valor en el cálculo |
|---|---|---:|
| C | Cantidad de respuestas Cumple | 1 punto cada una |
| P | Cantidad de respuestas Parcial | 0,5 puntos cada una |
| NC | Cantidad de respuestas No cumple | 0 puntos |
| NA | Cantidad de respuestas No aplica | Se excluye del denominador |
| T | Total de preguntas de esa lista | Incluye pendientes y NA antes de restar NA |

**Ejemplo didáctico de cinco preguntas:** dos C, una P, una NC y una NA.

```text
C = 2; P = 1; NC = 1; NA = 1; T = 5
Puntos = 2 + (0,5 × 1) = 2,5
Preguntas aplicables = 5 − 1 = 4
Resultado = (2,5 / 4) × 100 = 62,5 %
Brechas = P + NC = 1 + 1 = 2
```

**Guion sugerido:**

> El numerador representa los puntos obtenidos: cada Cumple aporta uno y cada Parcial aporta medio. No cumple aporta cero. El denominador es el total de preguntas menos las que no aplican. En este ejemplo obtenemos dos puntos y medio sobre cuatro preguntas aplicables: 62,5 %. Hay dos brechas, una Parcial y una No cumple.
>
> Una pregunta sin responder sigue contando en el denominador y aporta cero hasta que se conteste. Por eso mostramos también el número de pendientes y el avance de respuestas. La barra de avance de respuestas indica cuántas preguntas ya tienen una respuesta, incluidas las marcadas NA; no debe confundirse con el porcentaje de cumplimiento.

**Aclaración:** las ponderaciones y reglas se presentan como las establecidas en la guía de la actividad y los requisitos del proyecto. Los rangos de estado y decisiones adicionales deben explicarse como criterios académicos adoptados para este sistema.

## 6. Estados y casos especiales — Alexander (17:00–21:00)

**Mostrar la tabla:**

| Situación o porcentaje exacto | Estado en la aplicación |
|---|---|
| Ninguna respuesta C, P o NC; existen preguntas aplicables | No iniciado, 0 % |
| Hay respuestas evaluadas y el resultado es menor que 40 %, incluido 0 % | En inicio |
| Desde 40 % hasta menos de 80 % | En progreso |
| Desde 80 % hasta menos de 100 % | Casi conforme |
| 100 % con alguna respuesta C sin evidencia | Casi conforme, con aviso |
| 100 % y todas las respuestas C con evidencia | Conforme |
| Todas las preguntas son NA | Sin ítems aplicables; porcentaje no disponible |

**Guion sugerido:**

> El ejemplo de 62,5 % queda en En progreso. El sistema clasifica usando el valor sin redondear, aunque en pantalla muestre un decimal. Esto evita que un valor cercano a 100 se convierta en Conforme solo por redondeo.
>
> Hay dos situaciones que se prestan a confusión. Si todo está pendiente, el sistema muestra No iniciado. Si ya respondimos y todo es No cumple, también puede dar 0 %, pero el estado pasa a En inicio porque sí hubo evaluación.
>
> Si todas las preguntas son No aplica, el denominador sería cero. En lugar de dividir, mostramos que no hay ítems aplicables. Además, si el resultado numérico llega al 100 %, pero una respuesta Cumple no tiene enlace ni archivo de evidencia, el estado queda en Casi conforme hasta que se agregue evidencia.

**Mostrar si se cuenta con un escenario preparado:** una respuesta C sin evidencia y el aviso, luego agregar un enlace o archivo y observar el recálculo. No borrar ni modificar evidencias de una organización real para la presentación.

## 7. Tablero, promedio y reporte — Jerson (21:00–25:00)

**Fórmula usada para la organización:**

```text
Promedio de la organización = suma de porcentajes incluidos / cantidad de partes incluidas
```

Se toma la **evaluación más reciente de cada parte**. Se incluyen las que tienen al menos una respuesta evaluada C, P o NC y un porcentaje disponible; se excluyen las que no tienen respuestas evaluadas y las que no tienen ítems aplicables. Cada parte incluida pesa igual, aunque sus listas tengan distinta longitud.

**Ejemplo didáctico:** si las dos partes incluidas tienen 62,5 % y 80 %, el promedio es `(62,5 + 80) / 2 = 71,25 %`. La aplicación muestra el porcentaje con un decimal; no asigna un estado global a la organización mediante la tabla de rangos.

**Guion sugerido:**

> En el tablero vemos el resultado agregado de la organización, el detalle de su evaluación más reciente por parte y las brechas. Una brecha es una respuesta Parcial o No cumple; puede tener una acción de mejora y un responsable.
>
> El promedio del tablero es simple: suma los porcentajes de las partes incluidas y divide para el número de partes incluidas. No es el resultado de juntar todas las preguntas de todas las listas. El reporte CSV se genera con datos guardados; al abrirlo debemos comparar organización, respuestas y porcentaje con la pantalla.

**Mostrar:** tablero, una brecha y su acción, y exportación CSV si el navegador permite la descarga. Aclarar que las cifras reales dependerán de las respuestas registradas.

## 8. Gestión, pruebas y límites — Leidy (25:00–28:00)

**Mostrar:** plan, requisitos, diseño, evidencia de pruebas y documentación.

**Guion sugerido:**

> Organizamos el proyecto con productos de gestión e implementación: enunciado, plan, requisitos, diseño, código, pruebas y manuales. El propósito es poder relacionar lo que se pidió con lo que se implementó y verificó.
>
> Las pruebas automáticas cubren partes del servidor y de la interfaz, incluidos permisos, respuestas, listas, tablero y navegación. Antes de la exposición debemos ejecutar las pruebas en la versión exacta que mostraremos y anotar su resultado y fecha. Una prueba automática no sustituye una demostración completa en navegador ni la aceptación del cliente.
>
> La aplicación identifica las listas como preliminares. Sigue pendiente el contraste de tareas con los textos normativos aplicables. Por transparencia, no afirmamos que el sistema certifique una organización ni que una cantidad de preguntas demuestre cobertura completa.

Si se usan cifras de pruebas, verificarlas nuevamente para la versión final; no reutilizar números antiguos sin comprobarlos.

## 9. Cierre y preguntas — Todos (28:00–30:00)

**Cierre sugerido:**

> ISO-Guía 29110 reúne consulta, evaluación y seguimiento en un solo recorrido. El usuario puede ir de una ficha a una lista, registrar evidencias y revisar los resultados. Nuestro siguiente paso académico es completar el contraste de las listas y validar el sistema con el docente y el cliente.

Reparto sugerido: Ariel responde sobre la familia y las fuentes; Alexander sobre arquitectura, permisos y cálculo; Jerson sobre el recorrido y la interpretación del tablero; Leidy sobre rúbrica, planificación y evidencias. Todos deben poder explicar el flujo completo.

## Preguntas que podría hacer el docente

1. **¿Por qué P vale 0,5?** Porque es el peso que usa la fórmula de la actividad para una respuesta parcial; el sistema lo aplica como regla de cálculo.
2. **¿Qué ocurre con una pregunta pendiente?** Cuenta en el denominador y aporta cero. Se muestra aparte para que no se confunda con una respuesta No cumple.
3. **¿Qué pasa si todas son NA?** No se divide entre cero: se muestra que no hay ítems aplicables y no hay porcentaje.
4. **¿Por qué puede haber 100 % y Casi conforme?** Porque una respuesta Cumple no tiene evidencia; es una regla del proyecto para evitar presentar Conforme sin respaldo.
5. **¿El promedio de la organización pondera por cantidad de preguntas?** No. Es un promedio simple de los porcentajes incluidos, tomando la evaluación más reciente de cada parte.
6. **¿Es una certificación?** No. Es una autoevaluación académica con listas preliminares; una certificación requiere el proceso y el organismo correspondientes.
7. **¿Por qué se guardan versiones?** Para que una lista modificada no cambie retroactivamente las evaluaciones ya realizadas.
8. **¿Qué falta comprobar?** El contraste de tareas con los textos normativos aplicables, la revisión visual en navegador, la prueba en otro equipo y la aceptación real del cliente, según el estado de trabajo registrado.
9. **¿Qué sucede con los datos en Docker?** La configuración prevista monta un volumen para la base y evidencias. El equipo debe verificar el arranque y la persistencia en el equipo donde haga la demostración.

## Versión reducida si el docente mantiene 10 minutos

| Tiempo | Quién | Contenido |
|---|---|---|
| 0:00–1:00 | Leidy | Problema, objetivo y alcance académico. |
| 1:00–2:15 | Ariel | Familia, Perfil Básico y fuente oficial. |
| 2:15–3:00 | Alexander | Arquitectura y flujo de datos. |
| 3:00–5:30 | Jerson | Demostración: ficha, organización, respuesta y evidencia. |
| 5:30–7:30 | Ariel y Alexander | Fórmula, ejemplo de 62,5 %, estado y casos especiales. |
| 7:30–9:00 | Jerson | Tablero, promedio y reporte. |
| 9:00–10:00 | Leidy y equipo | Pruebas reales, límites y cierre. |

## Fuentes y archivos para preparar la exposición

- Guía de actividad ESPE, especialmente secciones 4.5, 6, 8 y 9 y tablas 4, 7, 9 y 10.
- `docs/requisitos.md`, reglas RN-01 a RN-11 y decisiones DP-02 a DP-09.
- `server/lib/score.dart` y `server/lib/score_service.dart`, implementación del cálculo y promedio.
- `docs/latex/listas_originales.pdf` y `docs/latex/trazabilidad_tabla7.pdf`, listas de trabajo y relación con la tabla 7.
- `docs/latex/diapositivas_demo.pdf`, siete diapositivas breves para acompañar la demostración.
- [Ficha oficial ISO/IEC 29110-5-1-2:2025](https://www.iso.org/standard/82669.html).

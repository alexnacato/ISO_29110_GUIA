# Guía para probar la aplicación desde cero

Esta guía es para alguien que abre la aplicación por primera vez. No necesitas saber ISO, evaluación ni programación. Sigue los pasos en orden y compara la pantalla con lo que dice **Deberías ver**. Si algo no coincide, detente en ese paso y apunta el nombre de la pantalla y el mensaje que apareció.

Para practicar con las cuentas y evaluaciones de Alexander, Leidy, Jerson y Ariel ya cargadas, abre la [guía de la demostración precargada](guia_demo_precargada.md).

## Antes de abrir la aplicación

La aplicación sirve para consultar fichas de la familia ISO/IEC 29110 y para que un equipo registre una evaluación de su trabajo. El recorrido completo es:

**consultar una ficha → crear la organización → dar de alta sus cuentas → asignar qué parte hace cada persona → registrar el trabajo que se va a evaluar → contestar preguntas y adjuntar pruebas → revisar el tablero → cerrar la evaluación → permitir que el cliente consulte el resultado → descargar informes.**

Piensa en el ejemplo como una tarea escolar en equipo. La organización es el equipo; la evaluación es una revisión de cómo trabajó; cada pregunta pide comprobar una práctica; una evidencia es un archivo o enlace que ayuda a demostrar la respuesta.

### Palabras que verás

| Palabra en la aplicación | Dicho de forma sencilla |
|---|---|
| **Biblioteca** | El catálogo para buscar las fichas y partes de ISO/IEC 29110. |
| **Ficha** | La página que explica una parte de la familia y enlaza su fuente oficial. |
| **Lista de verificación** | Las preguntas que se responden en una evaluación. |
| **Organización** | El equipo de trabajo que se va a evaluar. En esta prueba será “Mesa de Ayuda Demo”. |
| **Cuenta / rol de cuenta** | Quién puede entrar y qué pantallas generales puede usar. Por ejemplo, Evaluador o Consultor. |
| **Rol del Perfil Básico** | Qué función del equipo aporta una respuesta: GP, LT, AN, DIS, PR, ET o CL. Se asigna dentro de una organización. |
| **Borrador** | Una evaluación todavía abierta. El equipo puede guardar respuestas y seguir después. |
| **Corte finalizado** | Una evaluación cerrada. Conserva lo respondido y ya no se edita. |
| **Evidencia** | Un archivo o enlace relacionado con una respuesta. Debe apoyar lo que se afirma. |
| **Brecha** | Algo que falta o está incompleto y que el equipo puede mejorar. |

**Importante:** “Evaluador” es el permiso de la cuenta. “Analista” (AN), por ejemplo, es una función dentro del equipo. No son la misma clase de rol. La cuenta debe tener permiso para evaluar y además tener asignado en la organización el rol que corresponde a la pregunta.

## 1. Arranca una instancia de prueba

Usa la instancia de prueba en el puerto **8081** para no mezclar tus ejercicios con los datos habituales del puerto 8080. Abre PowerShell en la carpeta del proyecto `C:\Users\alexa\ISO_29110_GUIA` y ejecuta:

```powershell
$env:HOST_PORT = '8081'
docker compose -p iso29110_prueba_cero up -d --build app
```

Cuando termine, abre [http://localhost:8081](http://localhost:8081). Si Docker dice que el servicio ya está iniciado, eso está bien. Comprueba el estado con:

```powershell
docker compose -p iso29110_prueba_cero ps
```

La instancia de prueba conserva sus datos cuando se reinicia o recompila. **No borres volúmenes ni uses comandos `down -v`** si quieres conservar lo que registres.

### Iniciar sesión por primera vez

- Si ya existe una cuenta de administrador, pulsa **Iniciar sesión** y usa esa cuenta. Si no sabes su contraseña, el administrador de la instancia puede restablecerla; la aplicación no envía un correo automático para recuperar contraseñas.
- Solo si la base de prueba está vacía, crea el primer administrador desde PowerShell:

  ```powershell
  docker compose -p iso29110_prueba_cero exec app dart run bin/init_admin.dart /data/datos.sqlite admin@ejemplo.com "Alex"
  ```

  Escribe una contraseña de al menos 12 caracteres cuando la terminal la pida. Si responde **El administrador inicial ya existe**, no vuelvas a ejecutar la inicialización: inicia sesión con la cuenta que ya está creada o restablece su contraseña.

La biblioteca pública se puede explorar sin iniciar sesión. Para crear organizaciones, administrar cuentas y guardar evaluaciones debes entrar con una cuenta.

## 2. Módulo Biblioteca: aprende a encontrar una ficha

La pantalla inicial es **Biblioteca**. Aquí se consulta información; todavía no se está evaluando a nadie.

1. En el campo de búsqueda escribe `29110-5-1-2`. Borra el texto y prueba también `Perfil Básico`.
2. Selecciona una categoría y después quítala para volver a ver todos los resultados.
3. Pulsa **Mapa de la familia** o **Ver mapa**. El mapa sirve para ver cómo se relacionan las partes. Pulsa una ficha del mapa para abrirla.
4. Abre la ficha **29110-5-1-2**. Lee su descripción, edición, acceso y enlaces. Pulsa el enlace de la fuente oficial para comprobar a dónde lleva. Un enlace oficial de pago puede mostrar la información de la publicación y pedir compra para ver el texto completo; eso no significa que el enlace esté roto.
5. Pulsa **Consultar estructura de la lista**. Verás el total de preguntas y cuántas hay en cada apartado. Para leer las preguntas completas, entra a la evaluación del paso siguiente.
6. Prueba **Evaluar esta norma** o **Evaluar**. La aplicación te pedirá iniciar sesión y te llevará al flujo de evaluaciones.

La **ficha** es la página de la biblioteca que resume el tema y enlaza la publicación. La **norma oficial** es el documento publicado por ISO. La **lista de verificación** contiene las preguntas que usa la aplicación para evaluar al equipo.

## 3. Módulo Cuentas: quién puede entrar

Entra con la cuenta de administrador. En la esquina superior busca el icono de administración; púlsalo para abrir **Administración**. Entra en **Cuentas y roles**.

1. Pulsa **Nuevo usuario**.
2. Para la demostración crea estas cuatro cuentas. Escribe contraseñas distintas, de al menos 12 caracteres, y guárdalas en un lugar privado para poder volver a entrar.

   | Nombre | Correo | Rol de cuenta |
   |---|---|---|
   | María | `lider@ejemplo.com` | Evaluador |
   | Ana | `analisis@ejemplo.com` | Evaluador |
   | Diego | `equipo@ejemplo.com` | Evaluador |
   | Elena | `cliente@ejemplo.com` | Consultor |

3. Guarda cada cuenta. Si la aplicación muestra un error, lee el mensaje; revisa que el correo tenga formato válido y que la contraseña cumpla el mínimo.
4. Vuelve a la tabla. Deben aparecer las cuentas y el estado **Activo**.
5. En cada fila hay acciones para editar, restablecer contraseña y desactivar/reactivar la cuenta. No las uses en las cuentas principales hasta terminar la evaluación, porque podrías impedir que una persona vuelva a entrar.

**Qué significa cada cuenta:** María, Ana y Diego podrán trabajar en evaluaciones. Elena representa al cliente: podrá entregar el enunciado y consultar evaluaciones cerradas, pero no contestarlas ni cerrarlas.

## 4. Módulo Evaluaciones: crea una organización

Vuelve a la biblioteca y pulsa **Evaluaciones**. Si la pantalla es angosta, el botón puede mostrarse como un icono; pasa el cursor o tócalo para ver el nombre. Inicia sesión como administrador si todavía no lo hiciste.

1. Pulsa **Nueva organización**.
2. Escribe **Mesa de Ayuda Demo** como nombre.
3. Escribe `5` en **Número de personas**. Es el tamaño ficticio del equipo.
4. Deja **Perfil objetivo** en **Básico** para seguir esta demostración.
5. Pulsa **Guardar**.

La organización ahora es el espacio compartido del equipo. Al seleccionarla, la pantalla reúne sus listas disponibles y el historial de evaluaciones. Si todavía no hay evaluaciones, es normal que el historial esté vacío.

### Asigna qué función tiene cada persona

Desde el icono de administración, abre **Roles del Perfil Básico**. Selecciona **Mesa de Ayuda Demo**, selecciona una cuenta, marca las funciones y pulsa **Guardar roles**. Repite con cada cuenta:

| Cuenta | Marca estas funciones |
|---|---|
| María | GP y LT |
| Ana | AN y DIS |
| Diego | PR y ET |
| Elena | CL |

Los nombres completos aparecen junto a las siglas en la pantalla. Asigna solo CL a Elena. Vuelve a seleccionar cada cuenta después de guardar para comprobar que quedó guardado.

Si no asignas a alguien a esta organización, esa persona no debería verla. Si una cuenta solo tiene CL, no debe poder responder preguntas como si fuera integrante del equipo.

## 5. Módulo Enunciado del trabajo: de qué trata la evaluación

Sal de la sesión de administrador y entra como Elena (`cliente@ejemplo.com`). En **Evaluaciones**, selecciona **Mesa de Ayuda Demo** y pulsa **Enunciado del trabajo**.

El enunciado es una descripción breve del trabajo que el cliente pidió. Es el contexto que ayuda al equipo a decidir qué preguntas aplican.

1. En **Título**, escribe `Mesa de ayuda para registrar solicitudes`.
2. En **Alcance y entregables**, copia este ejemplo: `Registrar solicitudes, asignar un responsable y consultar su estado. Entregar la aplicación, instrucciones de uso y un acta de aceptación.`
3. Si quieres probar archivos, adjunta un PDF ficticio de menos de 5 MB. Si no tienes PDF, puedes guardar el texto sin adjuntar uno.
4. Pulsa **Guardar enunciado**.
5. Cierra sesión. Entra como María y abre el mismo enunciado. María debe poder leerlo. Elena puede escribirlo; el equipo puede consultarlo.

No confundas el PDF del enunciado con una evidencia de respuesta. El primero describe el encargo completo. Las evidencias se agregan después a preguntas concretas.

## 6. Módulo Evaluación: responde una pregunta

Entra como María. Abre **Evaluaciones**, selecciona **Mesa de Ayuda Demo** y busca `29110-5-1-2` en **Buscar una norma** o **Listas disponibles**. Pulsa **Iniciar**.

La pantalla que se abre es la lista de preguntas. Cada pregunta tiene un código, texto, proceso, evidencia esperada y roles habilitados. **Parámetros de evaluación** explica los criterios y el significado de los resultados.

### Haz una respuesta de prueba

1. Abre **BAS-01** y pulsa la opción para responderla.
2. En **Rol que evalúa esta pregunta**, elige **GP**. Si no eliges un rol, no se puede guardar: así queda identificado quién aporta la respuesta.
3. En **Resultado**, elige **Cumple**.
4. En **Responsable de la práctica**, escribe `María`. Este campo pregunta quién se responsabiliza de esa práctica; no se rellena automáticamente.
5. Pulsa **Guardar respuesta**.
6. Vuelve a BAS-01 y abre **Archivos de evidencia**. Pulsa **Seleccionar archivo**, elige un archivo ficticio, escribe su descripción y confirma con **Guardar archivo**. También puedes probar **Añadir enlace** con una dirección `https://` y una descripción.

Una respuesta guardada es parte del borrador compartido. No es todavía una evaluación publicada.

### Qué elegir en Resultado

| Opción | Úsala cuando… | Cómo afecta el porcentaje |
|---|---|---|
| **Cumple (C)** | La práctica se hizo y puedes explicar o demostrarlo. Añade evidencia. | Suma 1 punto; cuenta como completo con evidencia. |
| **Parcial (P)** | Se hizo una parte, pero falta algo. Explica qué falta en la observación. | Suma 0,5 puntos y aparece como brecha. |
| **No cumple (NC)** | La práctica aplica, pero no se hizo o no se pudo demostrar. Describe la brecha. | Suma 0 puntos y aparece como brecha. |
| **No aplica (NA)** | La práctica queda fuera del alcance por una razón concreta. Escribe el motivo. | Se excluye del cálculo. |
| **Sin responder** | Todavía no se revisó la pregunta. | No aporta puntos y sigue pendiente en el denominador. |

No elijas **No aplica** solo para quitar una pregunta incómoda. Debe existir una razón ligada al alcance del trabajo. Tampoco marques **Cumple** si no puedes respaldarlo.

### Comprueba que el borrador sea compartido y que los permisos funcionen

1. Cierra la sesión de María y entra como Ana. Vuelve a **Evaluaciones**, selecciona **Mesa de Ayuda Demo** y busca su lista. Debe aparecer **Continuar** para abrir el borrador que empezó María.
2. Contesta **BAS-23** con rol **AN**, resultado **Parcial**, responsable `Ana`, observación `Falta validar las prioridades con el cliente` y acción de mejora `Validar prioridades y guardar el acta`. Guarda.
3. Cierra sesión y entra como Diego. Pulsa **Continuar** y contesta **BAS-22** con rol **PR**, resultado **No cumple**, responsable `Diego`, una observación que diga qué falta y una acción para documentar y probar la instalación.
4. Entra como Elena. El borrador no debe ofrecerle respuestas. El cliente no participa en la evaluación de preguntas.
5. Vuelve a entrar como María. Ella debe ver las respuestas guardadas por Ana y Diego en el mismo borrador.

Los filtros por rol sirven para ver preguntas relacionadas con una función. El filtro no contesta la pregunta por ti. En cada respuesta todavía debes seleccionar el rol que efectivamente aporta.

## 7. Módulo Tablero: entiende los resultados

En **Evaluaciones**, con **Mesa de Ayuda Demo** seleccionada, pulsa **Ver tablero**. El tablero resume el estado de la organización; el detalle de una evaluación muestra las preguntas de un corte concreto.

Lee sus secciones así:

- **Promedio de partes:** promedio mostrado para las partes que tienen resultados.
- **Partes / estado / cumplimiento:** resultado más reciente de cada parte evaluada.
- **Distribución:** cuántas respuestas hay de cada tipo.
- **Por rol:** muestra qué funciones aportaron respuestas.
- **Brechas:** preguntas Parcial o No cumple que merecen seguimiento. Usa los filtros para ver una parte, proceso o resultado.
- **Historial:** conserva los cortes cerrados; sirve para comparar una evaluación anterior con otra posterior.

En el ejemplo de una lista de 47 preguntas con solo tres contestadas (**BAS-01=C**, **BAS-23=P**, **BAS-22=NC**) el cálculo aproximado es `(1 + 0,5) / 47 × 100 = 3,2 %`. Hay 44 preguntas pendientes y 2 brechas. El porcentaje bajo es correcto porque casi toda la lista sigue sin responder.

Un resultado **Conforme** no es una certificación ISO. Es un resultado de esta evaluación. El cálculo orienta la revisión del equipo; no sustituye una auditoría ni la consulta de la norma oficial.

## 8. Finaliza y permite que el cliente consulte

Vuelve al borrador como María. Revisa con el equipo las respuestas, sus observaciones y evidencias. Pulsa **Finalizar evaluación**.

1. Lee el aviso de preguntas pendientes o respuestas Cumple sin evidencia.
2. Si el aviso coincide con lo que el equipo decidió, confirma con **Confirmar finalización**. Si aún no están listos, cancela y continúa el borrador.
3. Una vez finalizado, abre el corte. Debe poder consultarse, pero ya no editarse.
4. Cierra sesión y entra como Elena. Selecciona la organización y abre el corte finalizado. Elena puede consultar los resultados y evidencias; no puede editar ni cerrar el corte.

Finalizar significa guardar una versión de la evaluación para consulta. Si después quieren medir mejoras, se inicia otro corte. El anterior queda en el historial para comparar.

## 9. Descarga los informes

Desde el detalle de un corte finalizado, abre el menú de descarga y prueba:

- **PDF:** documento cómodo para leer o presentar.
- **Excel (XLSX):** hoja para ordenar o revisar filas y columnas.
- **CSV:** texto tabular que puedes abrir en una hoja de cálculo.
- Desde **Ver tablero**, prueba **Descargar reporte consolidado PDF** para el resumen de la organización.

Abre cada archivo y confirma que tenga la organización, la parte, la versión de la lista y las respuestas de ese corte. Si el CSV aparece en una sola columna, al importarlo selecciona el separador punto y coma. Un informe debe corresponder al corte que estabas viendo, no a un borrador diferente.

## 10. Módulos de administración: qué hacen y cuándo usarlos

Estos módulos son para la cuenta Administrador. Se entra desde el icono de administración en la pantalla principal. No hacen parte de la respuesta normal a una evaluación.

### Cuentas y roles

Sirve para crear cuentas que pueden entrar, editar sus datos, asignar el permiso general Evaluador/Consultor/Administrador, desactivarlas o restablecerles la contraseña. Restablecerla cierra las sesiones de esa cuenta. No desactives tu único administrador.

### Roles del Perfil Básico

Sirve para decir qué función tiene cada cuenta dentro de cada organización. Se usa después de crear la organización y las cuentas. Los roles determinan qué preguntas puede aportar una persona. No cambian su correo ni su permiso general de cuenta.

### Familias y fichas públicas

Sirve para administrar las agrupaciones y fichas que aparecen en la Biblioteca y el Mapa de la familia. **Nueva familia** crea una agrupación. **Publicar ficha** añade una ficha a una familia. Editar cambia sus datos; **Archivar** la oculta del catálogo y de evaluaciones nuevas; **Restaurar** vuelve a mostrarla. El historial de evaluaciones existentes se conserva.

### Normas, apartados e ítems

Sirve para editar las preguntas de una lista. Abre la ficha correspondiente o entra por el módulo de administración. **Añadir norma** agrega una parte. **Clonar y editar en nueva versión** crea una copia para cambiar preguntas sin alterar los cortes históricos. En el editor puedes añadir apartados e ítems, definir evidencia esperada, roles permitidos y parámetros específicos por respuesta. **Guardar versión** la deja preliminar. Después usa **Activar para nuevas evaluaciones**. Activar no cambia las evaluaciones ya iniciadas.

Usa las listas incluidas para practicar. En Administración puedes consultar el estado de revisión de cada versión.

## 11. Prueba rápida de validaciones y recuperación

Hazlo después del recorrido principal o con cuentas de laboratorio:

1. Intenta iniciar sesión con una contraseña incorrecta. Debe rechazar el acceso.
2. En **Nuevo usuario**, intenta guardar una contraseña demasiado corta o un correo inválido. Debe impedir el registro.
3. En una pregunta Parcial, intenta guardar sin observación. Debe pedir la información que falta.
4. En una pregunta No aplica, intenta guardar sin motivo. Debe pedir una justificación.
5. En una pregunta, intenta guardar sin elegir el rol que aporta. Debe pedirlo.
6. Adjunta un archivo pequeño y un enlace con descripción. Comprueba que aparecen y se pueden abrir o descargar.
7. Restablece la contraseña de una cuenta de laboratorio desde **Cuentas y roles**. Comprueba que la anterior deja de servir y que la nueva permite entrar.
8. Desactiva esa cuenta y comprueba que no inicia sesión. Luego reactívala.
9. Como Evaluador o Consultor, intenta abrir Administración. No debe aparecer el acceso de administrador.

No existe recuperación automática por correo. Un administrador restablece la contraseña en **Cuentas y roles**. Para recuperar el acceso del administrador de prueba desde la terminal, usa el identificador correcto de la cuenta:

```powershell
docker compose -p iso29110_prueba_cero exec app dart run bin/reset_admin_password.dart /data/datos.sqlite admin@ejemplo.com
```

Escribe la nueva contraseña dos veces. Si aparece **Administrador activo no encontrado**, revisa el identificador utilizado al crear esa cuenta y que estás ejecutando el comando en la instancia correcta.

## 12. Si te pierdes: vuelve al hilo principal

Recuerda esta secuencia corta:

1. **Biblioteca:** encuentro la ficha y entiendo qué parte quiero revisar.
2. **Cuentas:** creo a las personas que entrarán.
3. **Evaluaciones:** creo el equipo/organización y escojo la lista.
4. **Roles del Perfil Básico:** digo qué función aporta cada cuenta en ese equipo.
5. **Enunciado del trabajo:** el cliente aclara qué pidió y qué se entregará.
6. **Evaluación:** el equipo responde preguntas y adjunta evidencias.
7. **Tablero:** reviso el avance y lo que hace falta.
8. **Finalizar evaluación:** cierro el corte cuando estamos listos.
9. **Reportes:** descargo y comparto el resultado guardado.

Si ves un botón que no aparece, primero comprueba con qué cuenta iniciaste sesión, qué organización está seleccionada y si esa cuenta tiene el rol de equipo asignado. Un cliente, un evaluador y un administrador no ven exactamente las mismas acciones.

## Registro sencillo de lo que probaste

Después de cada paso, escribe una línea con este formato:

| Paso | Qué hice | Qué esperaba | Qué ocurrió | ¿Coincide? |
|---|---|---|---|---|
| Ejemplo: guardar respuesta BAS-23 | Elegí AN, Parcial y escribí una observación | Debe guardarse y aparecer en el borrador | (escribe aquí) | Sí / No |

Así podrás explicar la aplicación con tus propias palabras y señalar exactamente dónde algo no funcionó.

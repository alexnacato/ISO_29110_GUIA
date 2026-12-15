# Datos listos para la demostración del equipo

Usen **Mesa de Ayuda ESPE Demo**, un proyecto ficticio para registrar solicitudes de soporte. Los nombres y las funciones del equipo salen del [README](../README.md#equipo). Las cuentas, el enunciado y los resultados son ejemplos para practicar.

Empiecen en [la aplicación de prueba](http://localhost:8081). Si necesitan ayuda para encontrar un botón, consulten la [guía desde cero](guia_principiante_recorrido.md).

## 1. El administrador prepara las cuentas y el equipo

Entren con el administrador de prueba. En **Administración → Cuentas y roles → Nuevo usuario**, creen las cuentas de la tabla con una contraseña de prueba de 12 caracteres o más por persona. Si alguien ya tiene cuenta, reutilícenla con el permiso correspondiente.

| Nombre | Correo de ejemplo | Rol de cuenta | Roles para esta organización |
|---|---|---|---|
| Leidy Saraguro | `leidy.demo@ejemplo.com` | Evaluador | **GP** · Gestor del proyecto |
| Ariel Llumiquinga | `ariel.demo@ejemplo.com` | Evaluador | **LT** · Líder técnico y **AN** · Analista |
| Alexander Ñacato | `alexander.demo@ejemplo.com` | Evaluador | **DIS** · Diseñador, **PR** · Programador y **ET** · Equipo de trabajo |
| Jerson Llumiquinga | `jerson.demo@ejemplo.com` | Consultor | **CL** · Cliente |

Alexander registra la prueba de integración como ET en este ejercicio. Jerson hace las comprobaciones de uso desde la cuenta del cliente y consulta el corte finalizado.

1. En **Evaluaciones → Nueva organización**, copien estos datos.

   | Campo | Valor |
   |---|---|
   | Nombre de la organización | Mesa de Ayuda ESPE Demo |
   | Número de personas | 4 |
   | Perfil objetivo | Básico |

2. Pulsen **Guardar**. En **Administración → Roles del Perfil Básico**, elijan la organización. Seleccionen una cuenta, marquen los roles de la última columna y pulsen **Guardar roles**. Repitan el paso con las cuatro cuentas.
3. Para ejecutar el ejemplo otra vez con un borrador vacío, creen otra organización con un sufijo, por ejemplo **Mesa de Ayuda ESPE Demo 2**, y asignen de nuevo sus roles.

## 2. Jerson registra lo que pidió el cliente

Jerson inicia sesión y entra en **Evaluaciones → Mesa de Ayuda ESPE Demo → Enunciado del trabajo**.

**Título**

```text
Prototipo de mesa de ayuda para la ESPE
```

**Alcance y entregables**

```text
Crear un prototipo web para que un estudiante registre una solicitud de soporte y consulte su estado. El operador podrá asignar un responsable y actualizar el estado. La demostración se realizará en una instalación local con datos ficticios. Se entregarán el prototipo, una guía de instalación y un registro de las pruebas de uso. El despliegue remoto queda fuera del alcance.
```

Para probar el adjunto, sube el [PDF del enunciado](../output/pdf/enunciado-mesa-ayuda-espe.pdf) y pulsa **Guardar enunciado**. Al volver a abrir la pantalla debe aparecer **Descargar PDF del enunciado**. Leidy entra después y comprueba que puede consultar el mismo texto.

## 3. Leidy inicia el borrador y el equipo lo completa

1. En la **Biblioteca**, busquen `29110-5-1-2`, abran la ficha del **Perfil Básico de software** y pulsen **Consultar estructura de la lista**. La versión inicial del ejercicio tiene **47 preguntas**. El cuadro muestra el total y los apartados.
2. Leidy abre **Evaluaciones**, selecciona **Mesa de Ayuda ESPE Demo** y pulsa **Iniciar** en `29110-5-1-2`. Para incluir BAS-44 con GP, utilicen la lista inicial v3 `preliminar-original-2026-12-14-v3` o una versión que permita esa asignación. En un borrador anterior, BAS-44 puede estar reservada a CL.
3. En cada pregunta, pulsen **Añadir detalles y evidencia**, elijan explícitamente **Rol que evalúa esta pregunta** y **Resultado**, copien los campos de abajo y pulsen **Guardar respuesta**. Si el formulario solicita fecha, usen la del día de la demostración.
4. Cuando cambie la persona, cierren sesión desde la Biblioteca, entren con la cuenta siguiente y pulsen **Continuar** en la misma lista de la misma organización.

Para guardar cada PDF, abran **Archivos de evidencia → Seleccionar archivo**, elijan el documento, escriban su descripción y pulsen **Guardar archivo**. El mensaje **Archivo guardado** confirma la carga.

### Leidy Saraguro · GP

| Pregunta | Resultado | Responsable de la práctica | Observación | Acción de mejora |
|---|---|---|---|---|
| **BAS-01** · Resultado que debe entregar el proyecto | **Cumple (C)** | Leidy Saraguro | El enunciado acordado describe el prototipo, su alcance y los entregables. | Dejar vacía. |
| **BAS-44** · Aceptación formal del producto | **Parcial (P)** | Leidy Saraguro | Jerson recibió el prototipo v0.1. La aceptación formal queda pendiente hasta probar la asignación de solicitudes y verificar la instalación. | Completar las pruebas con Jerson y registrar su decisión en el acta de aceptación. |

En **Archivos de evidencia**, adjunta el PDF del enunciado a BAS-01 con la descripción `Alcance y entregables del prototipo de mesa de ayuda`. Para BAS-44, adjunta el [PDF de evidencias](../output/pdf/evidencias-mesa-ayuda-espe.pdf) con la descripción `Página 3. Constancia de recepción del prototipo v0.1`.

### Ariel Llumiquinga · LT y AN

| Pregunta | Rol | Resultado | Responsable de la práctica | Observación | Acción de mejora |
|---|---|---|---|---|---|
| **BAS-21** · Revisión técnica del alcance | **LT** | **Cumple (C)** | Ariel Llumiquinga | El equipo técnico revisó el alcance del prototipo local antes de implementar y confirmó las funciones incluidas. | Dejar vacía. |
| **BAS-23** · Registro de las necesidades del software | **AN** | **Parcial (P)** | Ariel Llumiquinga | Se registraron la creación de solicitudes, la consulta de estado y la asignación. Aún falta documentar quién puede cerrar una solicitud y en qué condiciones. | Revisar el cierre con Jerson y añadir la regla a la lista de requisitos. |

Para BAS-21 adjunta el PDF de evidencias con la descripción `Página 1. Registro de revisión técnica del alcance`. Para BAS-23 puedes adjuntar el mismo PDF con la descripción `Página 1. Requisitos iniciales y regla de cierre pendiente`.

### Alexander Ñacato · DIS, PR y ET

| Pregunta | Rol | Resultado | Responsable de la práctica | Observación | Acción de mejora |
|---|---|---|---|---|---|
| **BAS-28** · Componentes principales de la solución | **DIS** | **Cumple (C)** | Alexander Ñacato | El diseño identifica el formulario web, el servicio de solicitudes y el almacenamiento local. | Dejar vacía. |
| **BAS-22** · Preparación del entorno de desarrollo | **PR** | **No cumple (NC)** | Alexander Ñacato | El equipo aún no tiene un entorno de desarrollo que otro integrante pueda instalar y poner en marcha siguiendo instrucciones. | Documentar los requisitos de instalación y preparar el entorno en el equipo de Ariel. |
| **BAS-36** · Prueba de integración | **ET** | **Parcial (P)** | Alexander Ñacato | El formulario guardó una solicitud y permitió consultarla. Queda pendiente comprobar el recorrido de asignación de responsable. | Ejecutar la prueba de asignación y guardar el resultado. |

Para BAS-28 adjunta el PDF de evidencias con la descripción `Página 2. Componentes de la solución`. Para BAS-36, usa `Página 2. Pruebas de integración del prototipo`. Descarga un adjunto desde la pregunta para comprobar que abre.

Para probar un enlace de evidencia antes de cerrar, abre **Archivos de evidencia → Añadir enlace** y pega la dirección HTTPS de un documento de prueba que puedan consultar. Escribe qué demuestra y comprueba que abre. El enlace de la fuente de ISO se prueba desde la Biblioteca.

## 4. Leidy comprueba el tablero y cierra el corte

Con la sesión de Leidy, abran **Evaluaciones → Ver tablero**. Si registraron exactamente las siete respuestas de la lista de 47, el resumen esperado es:

| Indicador | Valor esperado |
|---|---|
| Cumplimiento | **9,6 %**. Tres C suman 3 puntos y tres P suman 1,5. La NC suma 0. El cálculo es 4,5 ÷ 47 × 100. |
| Estado | **En inicio** |
| Pendientes | **40** |
| Brechas | **4**. Tres P y una NC. |
| Aportes | **GP 2, LT 1, AN 1, DIS 1, PR 1, ET 1** |

En **Brechas y acciones**, filtren por **NC** para encontrar **BAS-22** y su acción. Vuelvan al borrador y pulsen **Finalizar evaluación**. El aviso les mostrará las preguntas pendientes. Para cerrar el ejercicio, pulsen **Confirmar finalización**.

## 5. Jerson verifica lo que puede consultar y descarga los reportes

1. Antes de que Leidy cierre el corte, Jerson comprueba que el borrador no está en su historial. Después del cierre, vuelve a entrar y abre el corte **Finalizado**.
2. Comprueba que puede ver los resultados, las observaciones y los archivos. Busca **BAS-44** y lee por qué la recepción del prototipo quedó como Parcial.
3. En **Descargar reporte**, prueba **PDF**, **Excel (XLSX)** y **CSV**. Desde **Ver tablero**, descarga también el **reporte consolidado PDF**. Confirma que todos corresponden a **Mesa de Ayuda ESPE Demo**. Si el CSV abre en una sola columna, impórtalo con punto y coma como separador.

Cerrar el corte guarda las respuestas tal como están. La aceptación formal del producto del ejemplo sigue pendiente y eso queda registrado en BAS-44.

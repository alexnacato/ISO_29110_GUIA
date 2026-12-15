# Prueba guiada con los datos del equipo ya cargados

Abre la [app de demostración](http://127.0.0.1:8082/). Entra como Jerson para comprobar un resultado terminado o sigue los pasos desde la biblioteca para practicar el flujo completo.

Para exponer frente al ingeniero, usa el [guion de 20 minutos, con los clics y las frases](guion_demo_en_vivo.md).

## Qué vas a encontrar

| Organización | Qué hay dentro | Para qué usarla |
|---|---|---|
| **Mesa de Ayuda ESPE Demo** | Un enunciado con PDF, un corte finalizado con siete respuestas y un borrador compartido con dos respuestas. Ambos cortes usan el Perfil Básico de software. | Mostrar cómo colaboran Leidy, Ariel y Alexander y qué puede consultar Jerson como cliente. |

Un **corte** es una evaluación guardada. El **borrador** se puede completar. El **finalizado** se puede consultar y descargar. El tablero muestra, por cada parte evaluada, el corte más reciente que puede consultar la cuenta.

## Cuentas de la demostración

Todas las cuentas de la tabla usan la contraseña de prueba **`EspeDemo-29110!`**. Si vas a cambiar de cuenta, vuelve a la biblioteca y pulsa **Cerrar sesión**.

| Nombre | Correo | Qué hace |
|---|---|---|
| Administrador de demostración | `admin.demo@ejemplo.com` | Gestiona cuentas, equipos, fichas y listas. |
| Leidy Saraguro | `leidy.demo@ejemplo.com` | **GP**, gestiona el proyecto, revisa el tablero y finaliza la evaluación. |
| Ariel Llumiquinga | `ariel.demo@ejemplo.com` | **LT** y **AN**, revisa el alcance técnico y analiza requisitos. |
| Alexander Ñacato | `alexander.demo@ejemplo.com` | **DIS**, **PR** y **ET**, responde sobre diseño, programación e integración. |
| Jerson Llumiquinga | `jerson.demo@ejemplo.com` | **CL**, entrega el enunciado y consulta los cortes finalizados. |

## 1. Biblioteca, mapa y ficha

1. En la biblioteca, escribe `29110-5-1-2`. Abre la ficha del **Perfil Básico**. Revisa su edición, su acceso y el enlace a la publicación. En el mapa puedes abrir esa misma ficha desde su grupo.
2. Pulsa **Consultar estructura de la lista**. Debe mostrar **47 preguntas en total** con el conteo por apartado. La ficha te orienta hacia la publicación de ISO. La lista contiene las preguntas que la aplicación usa para evaluar.
3. Si vas a comprobar todos los enlaces de la biblioteca, recorre las fichas del [registro de fuentes](catalogo/fuentes.md). En cada una abre el enlace principal y, si aparecen, los de enmiendas, ediciones anteriores y proyectos. Compara el número de parte y la edición con el enlace que pulsaste. Para una edición de pago, comprueba que llegas a su ficha de publicación.

## 2. Jerson comprueba el enunciado y el corte finalizado

1. Inicia sesión como Jerson. En **Evaluaciones**, selecciona **Mesa de Ayuda ESPE Demo → Enunciado del trabajo**. Encontrarás el título **Prototipo de mesa de ayuda para la ESPE** y podrás usar **Descargar PDF del enunciado**.
2. Regresa a la organización. En el historial verás un corte finalizado de `29110-5-1-2`. Abre **BAS-01 → Archivos de evidencia**. Descarga el PDF de alcance y abre el enlace **Referencia del Perfil Básico**. El PDF documenta el alcance ficticio. El enlace lleva a la ficha de ISO.
3. Pulsa **Descargar reporte** y prueba **PDF**, **Excel (XLSX)** y **CSV**. Desde **Ver tablero**, usa también **Descargar reporte consolidado PDF**. Si Excel deja el CSV en una columna, impórtalo con punto y coma como separador.
4. En el tablero debes ver **9,6 %**, **4 brechas** y un corte en el historial. El borrador queda visible para el equipo cuando entra con una cuenta evaluadora.

## 3. El equipo completa el borrador

1. Entra como **Leidy**, selecciona **Mesa de Ayuda ESPE Demo → 29110-5-1-2 → Continuar**. Comprueba que **BAS-01** está en Cumple y **BAS-23** en Parcial. En el tablero de Leidy debe aparecer **3,2 %**, **45 pendientes** y **1 brecha** porque está viendo el borrador más reciente.
2. Entra como **Ariel**, pulsa **Continuar** y guarda **BAS-21** como **Cumple**, con rol **LT**. Comprueba que **BAS-23** ya tiene registrada su respuesta como AN.
3. Entra como **Alexander**, pulsa **Continuar** y guarda **BAS-28** como **Cumple** con **DIS**, **BAS-22** como **No cumple** con **PR** y **BAS-36** como **Parcial** con **ET**. Antes de guardar BAS-22, prueba dejar vacía la observación. El formulario debe pedirla. Como Alexander puedes trabajar en tus preguntas. El botón de cierre lo verás al entrar como Leidy.
4. Entra como **Leidy**, pulsa **Continuar** y guarda **BAS-44** como **Parcial**, con rol **GP**. Jerson recibió el prototipo en el escenario ficticio. Quedan por completar las pruebas antes de su aceptación formal.

La [ficha de datos por rol](datos_demo_equipo.md#3-leidy-inicia-el-borrador-y-el-equipo-lo-completa) contiene la observación, el responsable, la acción y el PDF de cada respuesta. Para adjuntar evidencia, guarda la respuesta, abre **Archivos de evidencia → Seleccionar archivo**, escribe la descripción y pulsa **Guardar archivo**. Revisa que el PDF aparezca en la lista.

- [Enunciado del trabajo en PDF](../output/pdf/enunciado-mesa-ayuda-espe.pdf)
- [Evidencias del ejercicio en PDF](../output/pdf/evidencias-mesa-ayuda-espe.pdf)

## 4. Tablero, cierre y consulta del cliente

1. Como Leidy, abre **Ver tablero**. Con las siete respuestas deberías ver **9,6 %**, **40 pendientes** y **4 brechas**. Tres Cumple aportan 3 puntos, tres Parcial aportan 1,5 y un No cumple aporta 0. El cálculo es `4,5 ÷ 47 × 100`.
2. En **Brechas y acciones**, filtra por **NC**. Debe quedar **BAS-22**. Lee el responsable y la acción para preparar el entorno en otro equipo.
3. Abre el borrador y pulsa **Finalizar evaluación**. Lee el aviso de pendientes. Para cerrar el ejercicio, pulsa **Confirmar finalización**. En el corte finalizado podrás consultar los datos guardados.
4. Vuelve a entrar como Jerson. Ahora debe ver **dos cortes finalizados** en el historial. Abre el nuevo corte y comprueba que aparecen las respuestas y los archivos que agregó el equipo.

## 5. Administración y repetición del recorrido

| Qué quieres probar | Qué hacer con la cuenta administradora |
|---|---|
| Crear organización y asignar roles desde la pantalla vacía | Crea **Mesa de Ayuda ESPE Ensayo**, con **4 personas** y perfil **Básico**. Asigna las cuentas y roles de la tabla inicial mediante **Roles del Perfil Básico**. Entra como Jerson y registra el enunciado. Como Leidy, pulsa **Iniciar** en el Perfil Básico de esa organización. |
| Crear, editar y recuperar una cuenta | En **Cuentas y roles**, crea **Cuenta de ensayo** con `ensayo.demo@ejemplo.com`, rol **Evaluador** y contraseña `EspeEnsayo-29110!`. Comprueba que inicia sesión, edita su nombre y restablece su clave a `EspeEnsayo-Nueva29110!`. Vuelve a entrar con la clave nueva. Prueba desactivarla y reactivarla. |

## Arranque y reinicio para otro ensayo

### Crear una copia de ensayo aislada

Con Docker Desktop abierto, actualiza tu copia de `main` y abre PowerShell en la raíz del proyecto. Cada integrante puede usar su nombre. Si comparten una máquina, elijan además un puerto libre distinto para cada persona.

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\iniciar-ensayo.ps1 -Nombre ariel -Puerto 8083
```

Abre [el ensayo de Ariel](http://127.0.0.1:8083/) y entra con las cuentas de demostración de esta guía. La primera vez se crean el proyecto `iso29110_ensayo_ariel` y su propio volumen con el borrador de **3,2 %** y **45 pendientes**. Repetir el comando con el mismo nombre conserva los avances. Para empezar otro ensayo desde cero, usa otro nombre y un puerto libre.

La exposición usa el proyecto `iso29110_demo_equipo` en el puerto **8082**. El script reserva ese puerto para la exposición. Si alternas entre puertos en el mismo navegador, cierra sesión antes de cambiar o abre el ensayo en otro perfil del navegador.

Para detener el ensayo de Ariel y conservar su avance, ejecuta:

```powershell
docker compose -f compose.demo.yaml -p iso29110_ensayo_ariel down
```

### Recuperar el estado guardado antes de exponer

En el equipo de la exposición, la copia local `output/demo-local/antes-de-exponer.tar.gz` conserva el punto de partida, incluidos el borrador de **3,2 %**, el corte finalizado y sus evidencias.

Si modificaste la demo y quieres recuperar ese estado, abre PowerShell en la raíz del repositorio y ejecuta el script con un puerto libre. El script restaura la copia en un volumen independiente y utiliza la imagen guardada de la aplicación.

```powershell
powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\restaurar-demo.ps1 -Puerto 8084
```

Abre [la copia restaurada en 8084](http://127.0.0.1:8084/) y verifica con Leidy que aparecen **3,2 %** y **45 pendientes**.

### Iniciar la demo de la exposición

Con Docker iniciado, abre PowerShell en la raíz del repositorio y ejecuta:

```powershell
docker compose -f compose.demo.yaml up -d --build
```

La primera vez se crea el volumen de la demostración y se cargan los datos. Los siguientes arranques conservan las respuestas, cuentas y cambios de ese volumen. Para ensayar con los datos iniciales, usa [una copia aislada](#crear-una-copia-de-ensayo-aislada).

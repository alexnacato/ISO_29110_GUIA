# Especificación de requisitos — ISO-Guía 29110

> **Actualización comunicada por Alexander en diciembre de 2026:** Jerson indicó que acepta la biblioteca pública y el acceso a funciones protegidas con correo y contraseña; no exige cambiar la contraseña inicial. Las cuentas anteriores que usan un identificador sin correo conservan acceso para permitir su migración por el administrador. Esta comunicación actualiza la interpretación operativa de DP-01; queda pendiente adjuntar el acta o confirmación directa de Jerson. Alexander también indicó que Ariel considera adecuadas las preguntas del Perfil Básico; esto no demuestra por sí solo un contraste de todas las tareas normativas.

> **Producto de trabajo ISO/IEC 29110:** Especificación de requisitos, de la actividad IS.2 (Análisis de requisitos de software) del Perfil Básico.
> **Base:** la descripción del producto «Especificación de requisitos» de la Guía del Perfil Básico ISO/IEC 29110-5-1-2, y los módulos, requisitos y reglas de la guía de actividad ESPE.

## 0. Control del documento

| Campo | Valor |
|---|---|
| Proyecto | ISO-Guía 29110: biblioteca digital, lista de verificación y tablero de estado |
| Documento | `docs/requisitos.md` |
| Versión | 1.0 |
| Estado del documento | Validado. Pasa a línea base al integrarse en `main` mediante la PR #9. Estados posibles: borrador → verificado → validado → línea base |
| Autor (AN) | Ariel Llumiquinga |
| Verificación (IS.2.3) | Aprobada por Alexander Ñacato en la PR #9 (2026-12-06) |
| Validación del cliente (IS.2.4) | Aprobada por Jerson Llumiquinga (CL) el 2026-12-06. Registro en `docs/evidencias/IS/validacion_requisitos.md` (PR #19) |
| Documento relacionado | `docs/trazabilidad.md` (matriz de trazabilidad) |

### Historial de cambios

| Versión | Fecha | Autor | Cambio |
|---|---|---|---|
| 0.1 | 2026-12-06 | Ariel Llumiquinga | Borrador inicial: estructura, introducción, descripción general, RF-01 a RF-16, reglas de negocio, requisitos de datos, de interfaz y no funcionales, y decisiones pendientes |
| 1.0 | 2026-12-06 | Ariel Llumiquinga | Registro de la verificación (PR #9) y de la validación del CL (PR #19): requisitos en estado «Validado» y DP-01 a DP-09 aceptadas sin modificaciones |

Una vez el documento esté en línea base, cualquier cambio se tramita como solicitud de cambio (GP.3) y se registra en esta tabla.

---

## 1. Introducción

### 1.1 Propósito del documento

Este documento define los requisitos del sistema ISO-Guía 29110. Es la base acordada con el cliente para:

- diseñar la arquitectura y el modelo de datos (IS.3);
- construir y probar los componentes (IS.4);
- preparar y ejecutar las pruebas de integración y aceptación (IS.5);
- comprobar, al cierre, que el producto entregado cumple lo acordado (GP.4).

Está dirigido al equipo de trabajo (GP, LT, AN, DIS, PR, ET), al cliente (CL) y al docente de la asignatura.

### 1.2 Alcance del producto

**ISO-Guía 29110** es una aplicación web que funciona como guía digital de la familia ISO/IEC 29110 y como herramienta de autoevaluación. Está pensada para entidades muy pequeñas (VSE), es decir, organizaciones, departamentos o proyectos de hasta 25 personas, y para quienes las asesoran o evalúan. Les permite conocer cada parte de la serie, llegar a su documento oficial y registrar, apartado por apartado, si una organización cumple lo que la norma establece, de forma ordenada y trazable.

El sistema se compone de siete módulos:

| Módulo | Función principal | Obligatoriedad |
|---|---|---|
| M1 Biblioteca o guía | Presentar la familia como un libro navegable: índice, grupos, buscador y mapa | Indispensable |
| M2 Ficha de cada norma | Mostrar código, título, edición, propósito, introducción, audiencia, perfiles, contenido y normas vinculadas | Indispensable |
| M3 Acceso al documento | Llevar al documento oficial indicando si el acceso es gratuito, de pago o institucional | Indispensable |
| M4 Lista de verificación | Evaluar cada ítem como Cumple, Cumple parcialmente, No cumple o No aplica, con evidencias | Indispensable |
| M5 Tablero de estado | Calcular el porcentaje de cumplimiento, asignar el estado de aplicación y mostrar gráficos y brechas | Indispensable |
| M6 Reportes | Exportar el estado de cada norma a PDF o a hoja de cálculo | Calificación máxima |
| M7 Administración | Gestionar normas, apartados, ítems y usuarios con roles | Calificación máxima |

**Contenido inicial:** las 14 partes individuales de la familia ISO/IEC 29110 que indica la Tabla 6 de la guía ESPE, cada una con su ficha y su lista de verificación.

**Extensibilidad:** la estructura de datos debe permitir incorporar en el futuro otras familias de normas, como ISO 9001 o ISO/IEC 25010, registrando contenido desde la administración y sin modificar el código fuente.

### 1.3 Fuera de alcance

- Almacenar o redistribuir copias de documentos ISO o IEC de pago. El sistema solo enlaza a la fuente autorizada.
- Reproducir textualmente el contenido de las normas. Las fichas son paráfrasis propias con cita de la fuente.
- Emitir certificaciones o dictámenes de conformidad. Los estados de aplicación son una convención académica y no sustituyen el dictamen de un organismo certificador acreditado.
- Cargar en esta versión familias de normas distintas de ISO/IEC 29110. El sistema queda preparado para hacerlo después.
- Una aplicación móvil nativa. El sistema es una aplicación web.
- Integrarse con sistemas externos, salvo los enlaces a las fuentes oficiales y los archivos exportados.

### 1.4 Referencias

| Referencia | Uso en este documento |
|---|---|
| Gamboa, D. (2026). *Guía de actividad proyecto final parcial 2: Desarrollo del sistema «ISO-Guía 29110»*. Universidad de las Fuerzas Armadas ESPE. | Fuente principal de módulos, requisitos, reglas, contenido y restricciones |
| ISO/IEC. (2011). *ISO/IEC TR 29110-5-1-2:2011. Guía del Perfil Básico*. International Organization for Standardization. | Proceso que aplica el equipo y estructura de la Especificación de requisitos |
| ISO/IEC. (2024a). *ISO/IEC 29110-1-1:2024. Part 1-1: Overview*. International Organization for Standardization. https://www.iso.org/standard/85337.html | Conceptos de VSE, perfiles y organización de la serie |
| Laporte, C. Y. (2016). *ISO/IEC 29110: Normas y guías de ingeniería de software y sistemas para entidades muy pequeñas* [Presentación]. Convención Informática 2016, La Habana, Cuba. | Contexto de la familia y de las listas de verificación |
| `docs/enunciado.md` (pendiente, GP) | Enunciado del trabajo. Esta especificación debe ser coherente con él |
| `docs/plan_proyecto.md` (pendiente, GP) | Plan del proyecto revisado al iniciar la implementación (IS.1) |
| `docs/trazabilidad.md` | Relación requisito → interfaz e implementación → prueba → estado y evidencia |
| `docs/catalogo/` | Fichas y listas de verificación de cada parte |
| `docs/evidencias/IS/validacion_requisitos.md` (CL) | Registro de la validación de esta especificación (IS.2.4) |

### 1.5 Definiciones y abreviaturas

| Término | Definición |
|---|---|
| VSE | Entidad muy pequeña: empresa, departamento, proyecto u organización que desarrolla software o sistemas con un equipo de hasta 25 personas |
| Familia | Conjunto de normas relacionadas; en esta versión, ISO/IEC 29110 |
| Norma o parte | Cada documento de la familia, identificado por su código; por ejemplo, 29110-5-1-2 |
| Tipo de documento | Grupo al que pertenece una parte: Visión general, Perfiles, Evaluación y certificación, o Guías |
| Perfil | Conjunto de prácticas adecuado al contexto de una VSE: Entrada, Básico, Intermedio o Avanzado |
| Ficha | Página de una parte con su información descriptiva (M2) |
| Tipo de acceso | Forma de obtener el documento oficial: gratuito, de pago o institucional |
| Apartado | Agrupación de ítems dentro de una norma: proceso, actividad o tema; por ejemplo, GP.1 |
| Ítem de verificación | Enunciado verificable de una lista, con evidencia esperada y rol responsable; por ejemplo, GP.1.1 |
| Organización o proyecto | Entidad que se evalúa, con nombre, número de personas y perfil objetivo |
| Evaluación | Aplicación de la lista de una norma a una organización, en una fecha y por un evaluador |
| Respuesta | Valor asignado a un ítem en una evaluación: C (Cumple), P (Cumple parcialmente), NC (No cumple) o NA (No aplica) |
| Ítem evaluado | Ítem con respuesta C, P o NC. Un ítem en NA o sin responder no se considera evaluado |
| Organización activa | Última organización elegida por el evaluador; el sistema la recuerda para abrir directamente su lista de verificación (RNF-01) |
| Evidencia | Archivo o enlace que respalda una respuesta |
| Porcentaje de cumplimiento | Resultado de la fórmula `[(C + 0,5 × P) / (T − NA)] × 100` |
| Estado de aplicación | Clasificación de una norma según su porcentaje: No iniciado, En inicio, En progreso, Casi conforme o Conforme |
| Brecha | Ítem respondido como No cumple o Cumple parcialmente, que requiere una acción de mejora |

| Abreviatura | Significado |
|---|---|
| RF / RNF | Requisito funcional / Requisito no funcional (códigos de la guía ESPE) |
| RN / RD / RI / RES | Regla de negocio / Requisito de datos y contenido / Requisito de interfaz / Restricción |
| SUP / DEP | Supuesto / Dependencia |
| DP | Decisión pendiente del cliente |
| CA | Criterio de aceptación |
| M1–M7 | Módulos del sistema |
| GP / IS | Procesos del Perfil Básico: Gestión del Proyecto / Implementación de Software |
| GP, LT, AN, CL, DIS, PR, ET | Roles del Perfil Básico: gestor del proyecto, líder técnico, analista, cliente, diseñador, programador y equipo de trabajo |

---

## 2. Descripción general

### 2.1 Perspectiva del producto

ISO-Guía 29110 es un sistema nuevo e independiente: no reemplaza ni amplía otro sistema existente. Se usa desde un navegador web y se organiza en tres capas:

```
           Usuarios: administrador · evaluador · consultor
                              │  navegador web
┌─────────────────────────────▼──────────────────────────────┐
│ Presentación    Pantallas M1–M7                            │
├────────────────────────────────────────────────────────────┤
│ Lógica          Búsqueda · cálculo de cumplimiento y estado│
│ de negocio      · brechas · permisos por rol · reportes    │
├────────────────────────────────────────────────────────────┤
│ Datos           Normas, apartados e ítems (editables sin   │
│                 recompilar) · organizaciones · evaluaciones│
│                 · respuestas · evidencias · usuarios       │
└───────────────┬───────────────────────────────┬────────────┘
                │ enlaces                       │ exportación
                ▼                               ▼
   Fuentes oficiales (catálogo ISO,     Archivos PDF u hoja
   organismo nacional, copia            de cálculo
   institucional)
```

La tecnología elegida por el equipo es **Flutter Web (Dart)**; su justificación se presenta en el informe técnico. El mecanismo concreto de persistencia y autenticación se decide en el diseño (IS.3) y debe cumplir RNF-02 y RNF-03.

### 2.2 Usuarios y roles

| Rol | Quién lo usa | Necesidad principal |
|---|---|---|
| Administrador | Responsable del contenido y de las cuentas | Mantener actualizadas las normas, apartados e ítems, y gestionar usuarios y roles |
| Evaluador | Persona que evalúa a una organización o proyecto | Registrar organizaciones, responder las listas, adjuntar evidencias y obtener el estado y los reportes |
| Consultor | Integrante de una VSE, estudiante o interesado | Conocer la familia, consultar las fichas y los resultados, sin modificar datos |

**Matriz de permisos**

| Operación | Administrador | Evaluador | Consultor |
|---|:---:|:---:|:---:|
| Consultar biblioteca, mapa y fichas (M1, M2) | Sí | Sí | Sí |
| Abrir el enlace al documento oficial (M3) | Sí | Sí | Sí |
| Registrar y editar organizaciones o proyectos (RF-05) | Sí | Sí | No |
| Crear evaluaciones y responder ítems (M4) | Sí | Sí | No |
| Adjuntar evidencias, observaciones, responsable y fecha (RF-08) | Sí | Sí | No |
| Ver tablero, brechas e historial (M5, RF-14) | Sí | Sí | Sí (DP-07) |
| Exportar reportes (M6) | Sí | Sí | Sí (DP-07) |
| Registrar, editar y eliminar familias, normas, apartados e ítems (M7) | Sí | No | No |
| Registrar, editar y eliminar usuarios y asignar roles (M7) | Sí | No | No |

Los permisos se comprueban en la lógica de negocio y en el acceso a datos, no solo ocultando botones en la pantalla (RNF-03). El acceso de usuarios sin sesión depende de DP-01.

### 2.3 Supuestos y dependencias

| ID | Tipo | Descripción |
|---|---|---|
| SUP-01 | Supuesto | Las fichas y listas de verificación las redactan los integrantes en `docs/catalogo/`. Se cargan en el sistema solo después de revisarse |
| SUP-02 | Supuesto | Para las partes de pago sin acceso autorizado, la ficha y la lista se basan en el resumen público de ISO y lo indican expresamente |
| SUP-03 | Supuesto | Las direcciones de las fuentes oficiales pueden cambiar. El equipo verifica cada enlace antes de la entrega y el administrador puede actualizarlo sin recompilar |
| SUP-04 | Supuesto | El sistema se usa con un navegador web actualizado y conexión a internet para abrir las fuentes oficiales |
| SUP-05 | Supuesto | Se dispone de un medio de despliegue para publicar la versión final y entregar al docente un usuario de prueba |
| DEP-01 | Dependencia | Enunciado del trabajo (GP.1). Si difiere de esta especificación, la diferencia se resuelve mediante solicitud de cambio |
| DEP-02 | Dependencia | Decisión de diseño sobre persistencia y autenticación (IS.3), que debe cumplir RNF-02 y RNF-03 |
| DEP-03 | Dependencia | Validación del cliente (IS.2.4) para pasar los requisitos a línea base |

### 2.4 Restricciones de diseño y construcción (RES)

| ID | Restricción | Origen |
|---|---|---|
| RES-01 | El sistema se desarrolla como aplicación web | Guía ESPE, 4.1 |
| RES-02 | La arquitectura separa al menos tres capas: presentación, lógica de negocio y datos | Guía ESPE, 4.8 |
| RES-03 | El contenido de las normas y de las listas de verificación se almacena en una base de datos o en archivos estructurados (JSON o YAML), de modo que se pueda revisar y corregir sin recompilar | Guía ESPE, 4.8 |
| RES-04 | El sistema no almacena ni redistribuye copias de documentos de pago. Solo enlaza directamente al archivo cuando ISO lo ofrece sin costo; en los demás casos dirige a la ficha oficial de ISO, a un organismo nacional de normalización o a la copia institucional autorizada | Guía ESPE, 4.7 |
| RES-05 | Toda información sobre las normas se redacta con paráfrasis propia y cita su fuente; no se acepta copia textual | Guía ESPE, 5 y 10 |
| RES-06 | La tecnología es Flutter Web (Dart), elegida por el equipo y justificada en el informe técnico | Decisión del equipo; guía ESPE, 4.1 |
| RES-07 | El código se versiona en GitHub con README, documentación y guía de uso | Guía ESPE, 4.1 |
| RES-08 | No se versionan contraseñas, tokens, datos personales reales ni documentos ISO de pago | Guía ESPE, 4.7; guía operativa del equipo |
| RES-09 | El cálculo del porcentaje y del estado de aplicación cuenta con pruebas automatizadas | Guía ESPE, 4.8 (aspecto valorado) |
| RES-10 | El manual técnico describe cómo respaldar y restaurar los datos del sistema (contenido, evaluaciones, evidencias y usuarios) | Propuesta del analista; guía ESPE, Tabla 9 (entregable 5) |

---

## 3. Requisitos funcionales (RF)

Los identificadores RF-01 a RF-15 son los de la guía ESPE (Tabla 2) y se mantienen para conservar la relación con la rúbrica. Cada requisito se refina con criterios de aceptación numerados (CA-xx.n). Los módulos M1 a M5 son indispensables para aprobar; M6 y M7 completan la calificación máxima.

Cuando la Tabla 1 de la guía exige una función mínima que la Tabla 2 no numera, se agrega como **requisito derivado** desde RF-16 en adelante, indicando su origen.

### 3.1 M1 Biblioteca y M2 Ficha de cada norma

#### RF-01. Listar las partes de la familia agrupadas por tipo de documento

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá listar todas las partes de la familia ISO/IEC 29110 registradas, agrupadas por tipo de documento: Visión general, Perfiles, Evaluación y certificación, y Guías. |
| Módulo | M1 Biblioteca o guía |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-01) |
| Origen | Guía ESPE: Tabla 2 (RF-01), Tabla 1 (M1) y Tabla 6 |
| Justificación | Es la puerta de entrada a la biblioteca. Sustenta el criterio «Biblioteca y fichas de normas (M1, M2)» de la rúbrica (20 %) |
| Datos | Familia (nombre); Norma (código, título, tipo) |
| Dependencias | RD-01 (contenido mínimo de 14 partes); RF-15 (alta de normas desde administración) |
| Método de verificación | Prueba (automatizada y manual) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-01.1** Dado que el catálogo contiene las partes de la Tabla 6, cuando el usuario abre la biblioteca, entonces el sistema muestra los cuatro grupos: Visión general, Perfiles, Evaluación y certificación, y Guías.
- **CA-01.2** Dado el contenido mínimo cargado, cuando se recorren los cuatro grupos, entonces aparecen las 14 partes individuales de la Tabla 6 (29110-5-6-1 y 29110-5-6-2 por separado), cada una en un solo grupo y sin repetirse.
- **CA-01.3** Dado un grupo visible, cuando el usuario lo revisa, entonces cada parte muestra al menos su código y su título, ordenadas de forma ascendente por código.
- **CA-01.4** Dado que el usuario selecciona una parte de la lista, cuando la abre, entonces el sistema muestra la ficha de esa parte (RF-02).
- **CA-01.5** Dado que un administrador registra una nueva parte con su tipo de documento (RF-15), cuando cualquier usuario vuelve a abrir la biblioteca, entonces la nueva parte aparece en su grupo sin modificar ni recompilar el código.

**Notas del analista**

- El grupo de cada parte es un dato de la norma (atributo «tipo» de la Tabla 5), no una lista escrita en el código. Así se cumple la extensibilidad de la sección 4.1 de la guía: incorporar otras familias o normas sin modificar el código fuente.

#### RF-02. Mostrar la ficha de cada parte con introducción propia y fuentes

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá mostrar, para cada parte, una ficha con su información descriptiva y una introducción redactada por el equipo con sus propias palabras, acompañada de las fuentes consultadas. |
| Módulo | M2 Ficha de cada norma |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-01) |
| Origen | Guía ESPE: Tabla 2 (RF-02), Tabla 1 (M1 «navegación por capítulos» y M2) y sección 5 |
| Justificación | El criterio «Biblioteca y fichas de normas (M1, M2)» de la rúbrica (20 %) exige información coherente, citada y redactada con paráfrasis propia |
| Datos | Norma (código, título, edición, tipo, audiencia, introducción); propósito, perfiles relacionados, contenido principal, normas vinculadas y fuentes de la ficha |
| Dependencias | RF-01; RD-02, RD-03; RES-05 |
| Método de verificación | Inspección (contenido y citas) y prueba (presentación y navegación) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-02.1** Dado que el usuario abre la ficha de una parte, cuando se carga, entonces ve su código, título, edición, propósito, introducción, audiencia, perfiles relacionados, contenido principal y normas vinculadas.
- **CA-02.2** Dado una ficha, cuando el usuario revisa la introducción, entonces ve junto a ella al menos una fuente consultada, con su referencia (autor, año y título) y, cuando exista, su URL.
- **CA-02.3** Dado que un campo de la ficha no tiene contenido registrado, cuando se muestra la ficha, entonces el sistema indica «Información no disponible» en lugar de dejar el campo vacío.
- **CA-02.4** Dado que la parte se relaciona con otras normas, cuando el usuario abre su ficha, entonces ve las normas vinculadas y el motivo de cada relación.
- **CA-02.5** Dado que el usuario está en una ficha, cuando quiere seguir leyendo como en un libro, entonces puede ir a la parte anterior o a la siguiente según el orden del índice, y volver al índice.
- **CA-02.6** Dado el contenido de las 14 partes, cuando el AN inspecciona las fichas, entonces ninguna introducción reproduce texto de los documentos ISO y cada afirmación técnica se puede rastrear a una fuente citada.

**Notas del analista**

- El RF-02 de la guía menciona la introducción y las fuentes. Aquí se integra también el contenido de la ficha que exige la Tabla 1 para M2, porque todo se presenta en la misma pantalla y se verifica junto.
- Las normas vinculadas que también están registradas en el sistema podrán enlazarse a su ficha. No es obligatorio para aceptar el requisito.

#### RF-03. Mostrar el mapa gráfico de la familia y navegar desde él

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá mostrar un mapa gráfico de la familia ISO/IEC 29110 desde el cual se pueda abrir la ficha de cada parte. |
| Módulo | M1 Biblioteca o guía |
| Prioridad | Media según la guía. Es una función mínima de M1, que es indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-01) |
| Origen | Guía ESPE: Tabla 2 (RF-03) y Tabla 1 (M1 «mapa de la familia») |
| Justificación | Da una visión de conjunto de la estructura de la serie, que es el primer objetivo específico y el primer resultado de aprendizaje de la actividad |
| Datos | Norma (código, título, tipo); normas vinculadas, si el mapa muestra relaciones |
| Dependencias | RF-01, RF-02, RNF-07 |
| Método de verificación | Prueba y demostración |
| Estado | Validado |

**Criterios de aceptación**

- **CA-03.1** Dado el contenido mínimo cargado, cuando el usuario abre el mapa, entonces ve las 14 partes como elementos gráficos organizados por tipo de documento.
- **CA-03.2** Dado el mapa visible, cuando el usuario selecciona un elemento, entonces se abre la ficha de esa parte.
- **CA-03.3** Dado un usuario que solo usa el teclado, cuando recorre el mapa, entonces puede llegar a cada elemento con la tecla Tab y abrir su ficha con Enter. Cada elemento tiene un texto alternativo con su código y título (RNF-07).
- **CA-03.4** Dado que un administrador registra una nueva parte (RF-15), cuando se vuelve a abrir el mapa, entonces la parte aparece en su grupo sin modificar ni recompilar el código.

**Notas del analista**

- El mapa podrá mostrar también las relaciones entre partes (normas vinculadas). No es obligatorio para aceptar el requisito.

#### RF-16. Buscar partes por palabra clave (requisito derivado)

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá permitir buscar partes por palabra clave en su código, su título y el contenido de su ficha. |
| Módulo | M1 Biblioteca o guía |
| Prioridad | Alta. Función mínima de M1, que es indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-01) |
| Origen | Guía ESPE: Tabla 1 (M1 «buscador por palabra clave»). La Tabla 2 no lo numera |
| Justificación | Permite encontrar una parte sin conocer su código y completa las funciones mínimas de M1 |
| Datos | Norma (código, título, propósito, introducción, audiencia, contenido principal) |
| Dependencias | RF-01, RF-02 |
| Método de verificación | Prueba (automatizada) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-16.1** Dado el contenido mínimo, cuando el usuario busca un fragmento de código, por ejemplo «5-1-2», entonces aparece esa parte en los resultados.
- **CA-16.2** Dado el contenido mínimo, cuando el usuario busca una palabra que aparece en el título o en la ficha de una parte, por ejemplo «ágil», entonces esa parte aparece en los resultados.
- **CA-16.3** Dado un término con distinta escritura, cuando el usuario busca «BASICO», «básico» o «basico», entonces obtiene los mismos resultados: la búsqueda no distingue mayúsculas ni tildes.
- **CA-16.4** Dado un término que no aparece en ninguna parte, cuando el usuario busca, entonces el sistema muestra «No se encontraron partes para "término"» y permite limpiar la búsqueda.
- **CA-16.5** Dado una lista de resultados, cuando el usuario selecciona uno, entonces se abre la ficha de esa parte.
- **CA-16.6** Dado que el campo de búsqueda está vacío, cuando el usuario lo deja así, entonces se muestra la lista completa agrupada (RF-01).

### 3.2 M3 Acceso al documento

#### RF-04. Incluir en cada ficha el botón para descargar o consultar la norma

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá incluir en cada ficha un botón «Descargar o consultar norma» que lleve al documento oficial o a su fuente autorizada, e indicar junto a él el tipo de acceso. |
| Módulo | M3 Acceso al documento |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-01) |
| Origen | Guía ESPE: Tabla 2 (RF-04), Tabla 1 (M3) y sección 4.7 |
| Justificación | El criterio «Acceso a documentos (M3)» de la rúbrica (10 %) exige un botón funcional en cada norma, enlaces verificados, tipo de acceso indicado y ninguna redistribución indebida |
| Datos | Norma (enlace oficial, tipo de acceso) |
| Dependencias | RF-02; RES-04; RF-15 (actualizar enlaces) |
| Método de verificación | Prueba (enlaces) e inspección (tipo de acceso y ausencia de copias de pago) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-04.1** Dado el contenido mínimo, cuando el usuario abre cualquiera de las 14 fichas, entonces ve el botón «Descargar o consultar norma».
- **CA-04.2** Dado una ficha, cuando el usuario mira el botón, entonces ve junto a él el tipo de acceso: «Gratuito», «De pago» o «Institucional».
- **CA-04.3** Dado una ficha, cuando el usuario pulsa el botón, entonces la URL registrada se abre en una pestaña nueva y el sistema sigue abierto.
- **CA-04.4** Dado el tipo de acceso de una parte, cuando se revisa su enlace, entonces corresponde a lo que permite la sección 4.7: el documento o la página oficial de ISO donde se obtiene sin costo, si es gratuito; la ficha oficial del catálogo de ISO o de un organismo nacional de normalización, si es de pago; o la copia que la universidad adquirió, si es institucional.
- **CA-04.5** Dado el sistema y su repositorio, cuando se inspeccionan, entonces no contienen copias de documentos ISO o IEC de pago.
- **CA-04.6** Dado una parte sin enlace registrado, cuando el usuario abre su ficha, entonces el botón aparece deshabilitado con el aviso «Enlace no disponible», nunca como un enlace roto o vacío.
- **CA-04.7** Dado la versión candidata a entrega, cuando se prueban las 14 URL, entonces cada una abre la página esperada, y la prueba queda registrada con su fecha.

**Notas del analista**

- El administrador puede corregir el enlace y el tipo de acceso sin recompilar (RF-15, RES-03). Esto cubre el caso de que ISO cambie una dirección (SUP-03).

### 3.3 Organizaciones y M4 Lista de verificación

#### RF-05. Registrar organizaciones o proyectos a evaluar

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá permitir registrar organizaciones o proyectos a evaluar, con su nombre, el número de personas de su equipo y su perfil objetivo. |
| Módulo | M4 Lista de verificación (datos previos a la evaluación) |
| Prioridad | Alta |
| Actores | Administrador y evaluador |
| Origen | Guía ESPE: Tabla 2 (RF-05) y Tabla 5 (entidad Organización o proyecto) |
| Justificación | Sin organización no hay evaluación ni tablero por organización (RF-09, RF-11). El entregable 6 exige el reporte de una organización de ejemplo |
| Datos | Organización o proyecto (nombre, número de personas, perfil objetivo) |
| Dependencias | Ninguna |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-05.1** Dado un evaluador con sesión iniciada, cuando registra una organización con nombre, número de personas y perfil objetivo, entonces se guarda y aparece en la lista de organizaciones.
- **CA-05.2** Dado el formulario de registro, cuando falta el nombre, el número de personas o el perfil objetivo, entonces no se guarda y el sistema indica qué campo falta.
- **CA-05.3** Dado el campo «número de personas», cuando se ingresa un valor que no es un número entero mayor o igual a 1, entonces el sistema lo rechaza con un mensaje.
- **CA-05.4** Dado un número de personas mayor que 25, cuando se guarda, entonces el registro se acepta, pero el sistema advierte que supera el tamaño de una VSE.
- **CA-05.5** Dado el campo «perfil objetivo», cuando el usuario lo completa, entonces elige de una lista: Entrada, Básico, Intermedio o Avanzado.
- **CA-05.6** Dado una organización registrada, cuando el evaluador la edita y vuelve a abrir el sistema, entonces ve los cambios guardados (RNF-02).
- **CA-05.7** Dado un nombre igual al de una organización existente, cuando se intenta guardar, entonces el sistema advierte que ya existe.
- **CA-05.8** Dado un usuario con rol consultor, cuando intenta registrar o editar una organización, entonces el sistema no se lo permite (RNF-03).

**Notas del analista**

- Una organización con evaluaciones registradas no se elimina, para conservar su historial (RF-14).
- La lista de perfiles se guarda como dato, no en el código, para poder adaptarla a otras familias de normas.

#### RF-06. Presentar la lista de verificación de cada parte

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá presentar la lista de verificación de cada parte, organizada por proceso, actividad y tarea cuando corresponda, para evaluarla en una organización. |
| Módulo | M4 Lista de verificación |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador y evaluador |
| Origen | Guía ESPE: Tabla 2 (RF-06), Tabla 1 (M4), sección 6 y Tabla 5 (Apartado, Ítem de verificación, Evaluación) |
| Justificación | El criterio «Listas de verificación (M4)» de la rúbrica (20 %) exige ítems completos por norma |
| Datos | Norma; Apartado (código, nombre, orden); Ítem de verificación (código, enunciado, producto esperado, rol responsable); Evaluación (fecha, evaluador, norma); Organización o proyecto |
| Dependencias | RF-02, RF-05; RD-04 a RD-06 |
| Método de verificación | Prueba e inspección |
| Estado | Validado |

**Criterios de aceptación**

- **CA-06.1** Dado que el evaluador está en la ficha de una parte, cuando pulsa «Evaluar esta norma», entonces se abre la lista de verificación de esa parte para la organización elegida.
- **CA-06.2** Dado que se inicia una evaluación, cuando se crea, entonces queda registrada con la organización, la norma, la fecha actual y el evaluador en sesión, sin que este los escriba.
- **CA-06.3** Dado una lista abierta, cuando el evaluador la revisa, entonces ve los ítems agrupados por apartado y en el orden definido. Si la parte tiene procesos (por ejemplo, GP e IS), los apartados se agrupan además por proceso.
- **CA-06.4** Dado un ítem de la lista, cuando se muestra, entonces se ven su código, su enunciado, la evidencia esperada y el rol responsable.
- **CA-06.5** Dado una evaluación en curso, cuando el evaluador revisa la lista, entonces ve su avance como «ítems respondidos / total de ítems».
- **CA-06.6** Dado el contenido mínimo, cuando se intenta evaluar cada una de las 14 partes, entonces todas tienen su lista disponible.
- **CA-06.7** Dado que ya existe una evaluación en curso de la misma organización y la misma norma, cuando el evaluador pulsa «Evaluar esta norma», entonces el sistema le ofrece continuarla en lugar de crear otra.

**Notas del analista**

- El modelo de la Tabla 5 tiene Apartado → Ítem. Para agrupar por proceso y calcular el porcentaje por proceso (RF-09), cada apartado debe registrar a qué proceso pertenece (por ejemplo, GP o IS). Se detalla en RD-06 y RD-07.

#### RF-07. Marcar cada ítem con uno de los cuatro valores de respuesta

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá permitir marcar cada ítem de la lista como Cumple, Cumple parcialmente, No cumple o No aplica. |
| Módulo | M4 Lista de verificación |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador y evaluador |
| Origen | Guía ESPE: Tabla 2 (RF-07), Tabla 1 (M4) y Tabla 5 (Respuesta) |
| Justificación | El criterio «Listas de verificación (M4)» de la rúbrica (20 %) exige los cuatro valores de respuesta |
| Datos | Respuesta (ítem, valor) |
| Dependencias | RF-06; RN (valores de respuesta) |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-07.1** Dado un ítem de una evaluación en curso, cuando el evaluador lo revisa, entonces ve exactamente cuatro opciones con su nombre completo: Cumple, Cumple parcialmente, No cumple y No aplica.
- **CA-07.2** Dado un ítem, cuando el evaluador elige un valor, entonces queda registrado. Un ítem tiene un solo valor a la vez; elegir otro reemplaza el anterior.
- **CA-07.3** Dado un ítem al que aún no se le asignó valor, cuando se muestra la lista, entonces aparece como «Sin responder», distinto de los cuatro valores.
- **CA-07.4** Dado una evaluación con respuestas registradas, cuando el usuario cierra el sistema y lo vuelve a abrir, entonces las respuestas siguen ahí (RNF-02).
- **CA-07.5** Dado un usuario con rol consultor, cuando intenta marcar un ítem, entonces el sistema no se lo permite (RNF-03).
- **CA-07.6** Dado una evaluación finalizada, cuando alguien intenta cambiar una respuesta, entonces el sistema no lo permite. El nuevo avance se registra en una evaluación nueva (RF-14; ver DP-08).

**Notas del analista**

- RNF-01 exige que un usuario nuevo marque un ítem en **menos de tres clics** desde la ficha, es decir, en dos como máximo. Si el evaluador tuviera que abrir la lista, elegir la organización y luego marcar, serían tres. Por eso el diseño debe recordar una **organización activa** (la última elegida): desde la ficha, un clic abre la lista y otro marca el ítem.

#### RF-08. Adjuntar evidencias y registrar observación, responsable y fecha

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá permitir adjuntar a cada respuesta una o más evidencias, como archivo o como enlace, y registrar su observación, su responsable y su fecha. |
| Módulo | M4 Lista de verificación |
| Prioridad | Media |
| Actores | Administrador y evaluador |
| Origen | Guía ESPE: Tabla 2 (RF-08), Tabla 1 (M4) y Tabla 5 (Respuesta y Evidencia) |
| Justificación | El nivel excelente del criterio «Listas de verificación (M4)» exige evidencias adjuntas; sin ellas la lista queda en «aceptable» |
| Datos | Respuesta (observación, responsable, fecha); Evidencia (tipo, ruta, descripción) |
| Dependencias | RF-07; DP-05 |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-08.1** Dado una respuesta, cuando el evaluador agrega una evidencia de tipo enlace, entonces el sistema acepta direcciones que empiezan por `http://` o `https://` y rechaza las demás con un mensaje.
- **CA-08.2** Dado una respuesta, cuando el evaluador agrega una evidencia de tipo archivo, entonces el sistema acepta archivos PDF, PNG, JPG, DOCX y XLSX de hasta 10 MB, y rechaza los demás indicando el motivo.
- **CA-08.3** Dado una evidencia nueva, cuando se guarda, entonces debe tener una descripción breve de lo que demuestra.
- **CA-08.4** Dado una respuesta con varias evidencias, cuando el evaluador la revisa, entonces ve cada una con su tipo y descripción, y puede abrirla, descargarla o eliminarla mientras la evaluación esté en curso.
- **CA-08.5** Dado una respuesta, cuando el evaluador registra la observación, el responsable y la fecha, entonces se guardan con ella. La fecha propone por defecto el día actual y se puede cambiar.
- **CA-08.6** Dado una respuesta con evidencias, cuando el usuario cierra el sistema y lo vuelve a abrir, entonces las evidencias, incluidos los archivos, siguen disponibles (RNF-02).
- **CA-08.7** Dado un usuario con rol consultor, cuando intenta agregar o modificar evidencias, entonces el sistema no se lo permite (RNF-03).

**Notas del analista**

- El **responsable** es la persona de la organización evaluada a cargo de esa práctica. No es el evaluador, que se registra en la evaluación (CA-06.2).
- Los formatos y el tamaño máximo de archivo son una propuesta del análisis. Se confirman en el diseño según el almacenamiento elegido (DEP-02).

### 3.4 M5 Tablero de estado

#### RF-09. Calcular automáticamente el porcentaje de cumplimiento

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá calcular automáticamente el porcentaje de cumplimiento por norma, por proceso y por organización. |
| Módulo | M5 Tablero de estado |
| Prioridad | Alta. Módulo indispensable |
| Actores | El sistema calcula; administrador, evaluador y consultor consultan el resultado (ver DP-07) |
| Origen | Guía ESPE: Tabla 2 (RF-09) y sección 4.5 |
| Justificación | El criterio «Estado y tablero (M5)» de la rúbrica (15 %) exige un cálculo correcto según la fórmula |
| Datos | Respuesta (valor); Ítem de verificación; Apartado (proceso); Evaluación (porcentaje); Organización o proyecto |
| Dependencias | RF-07; RN-01 a RN-03, RN-05 a RN-08, RN-10 |
| Método de verificación | Prueba automatizada (RES-09) y análisis (comparación con cálculo manual) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-09.1** Dado una evaluación con T = 10, C = 4, P = 2, NC = 2 y NA = 2, cuando el sistema calcula, entonces el cumplimiento de la norma es 62,5 % (`(4 + 0,5 × 2) / (10 − 2) × 100`).
- **CA-09.2** Dado una evaluación en curso, cuando el evaluador cambia una respuesta, entonces el porcentaje se actualiza de inmediato, sin que el usuario pida recalcular.
- **CA-09.3** Dado una evaluación de 29110-5-1-2 con 6 ítems de GP (C = 3, P = 2, NC = 1) y 4 ítems de IS (C = 4), cuando el sistema calcula, entonces muestra GP = 66,7 %, IS = 100,0 % y la norma = 80,0 % (RN-07).
- **CA-09.4** Dado una organización con dos normas evaluadas, con 62,5 % y 77,5 %, cuando se consulta su cumplimiento, entonces el sistema muestra 70,0 % (RN-08, sujeto a DP-09).
- **CA-09.5** Dado una norma con todos sus ítems en NA, cuando el sistema calcula, entonces no se produce un error de división y se muestra según RN-06 (DP-02).
- **CA-09.6** Dado una evaluación con T = 10, C = 5 y 5 ítems sin responder, cuando el sistema calcula, entonces el cumplimiento es 50,0 % y se indica «5 ítems sin responder» (RN-06, sujeto a DP-04).
- **CA-09.7** Dado un cumplimiento con más de un decimal, cuando se muestra, entonces aparece con un decimal, pero el estado se asigna con el valor exacto (RN-05).
- **CA-09.8** Dado el código del cálculo, cuando se ejecutan las pruebas automatizadas, entonces cubren los casos CA-09.1 a CA-09.7 y todos pasan.

**Notas del analista**

- El porcentaje de la norma no es el promedio de sus procesos: en CA-09.3, el promedio de GP e IS daría 83,3 %, pero la fórmula sobre todos los ítems da 80,0 %. Las pruebas deben comprobar esa diferencia.

#### RF-10. Asignar automáticamente el estado de aplicación

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá asignar a cada norma evaluada su estado de aplicación según las reglas de la Tabla 4. |
| Módulo | M5 Tablero de estado |
| Prioridad | Alta. Módulo indispensable |
| Actores | El sistema asigna; los usuarios consultan |
| Origen | Guía ESPE: Tabla 2 (RF-10), sección 4.5 y Tabla 4 |
| Justificación | El criterio «Estado y tablero (M5)» de la rúbrica (15 %) exige estados automáticos |
| Datos | Evaluación (porcentaje, estado); Respuesta (valor); Evidencia |
| Dependencias | RF-09; RN-04 a RN-06 |
| Método de verificación | Prueba automatizada (RES-09) |
| Estado | Validado |

**Criterios de aceptación**

- **CA-10.1** Dado los siguientes cumplimientos de una norma con ítems evaluados, cuando el sistema asigna el estado, entonces obtiene:

  | Cumplimiento | Estado esperado |
  |---|---|
  | 25,0 % | En inicio |
  | 39,9 % | En inicio |
  | 40,0 % | En progreso |
  | 79,9 % | En progreso |
  | 80,0 % | Casi conforme |
  | 99,9 % | Casi conforme |
  | 100,0 %, con evidencia en todos los ítems C | Conforme |

- **CA-10.2** Dado una norma sin ítems evaluados, cuando se consulta, entonces su estado es «No iniciado».
- **CA-10.3** Dado los casos especiales de RN-06 (todos NA, 0 % con ítems evaluados, 100 % sin evidencia completa), cuando el sistema asigna el estado, entonces aplica la decisión tomada en DP-02, DP-03 y DP-05.
- **CA-10.4** Dado un estado asignado, cuando un usuario intenta cambiarlo a mano, entonces el sistema no lo permite: el estado solo cambia cuando cambian las respuestas.
- **CA-10.5** Dado una norma con estado, cuando se muestra, entonces aparecen el nombre del estado y su interpretación según la Tabla 4.
- **CA-10.6** Dado cualquier pantalla o reporte que muestre estados, cuando se consulta, entonces incluye el aviso de que los rangos son una convención académica y no sustituyen el dictamen de un organismo certificador acreditado.

#### RF-11. Mostrar el tablero con indicadores y gráficos

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá mostrar un tablero con indicadores y gráficos del avance de cada norma para una organización. |
| Módulo | M5 Tablero de estado |
| Prioridad | Alta. Módulo indispensable |
| Actores | Administrador, evaluador y consultor (ver DP-07) |
| Origen | Guía ESPE: Tabla 2 (RF-11) y Tabla 1 (M5) |
| Justificación | El criterio «Estado y tablero (M5)» de la rúbrica (15 %) exige gráficos claros |
| Datos | Organización o proyecto; Evaluación (norma, fecha, porcentaje, estado); Respuesta |
| Dependencias | RF-09, RF-10, RF-12; RNF-07 |
| Método de verificación | Prueba y demostración |
| Estado | Validado |

**Criterios de aceptación**

- **CA-11.1** Dado una organización seleccionada, cuando el usuario abre el tablero, entonces ve todas las partes registradas (las 14 del contenido mínimo) con su cumplimiento, su estado y la fecha de su evaluación más reciente. Las partes sin evaluar aparecen como «No iniciado».
- **CA-11.2** Dado el tablero, cuando se muestra, entonces incluye un gráfico con el cumplimiento de cada norma evaluada.
- **CA-11.3** Dado el tablero, cuando el usuario selecciona una norma con procesos (por ejemplo, 29110-5-1-2), entonces ve el cumplimiento de cada proceso.
- **CA-11.4** Dado el tablero, cuando se muestra, entonces presenta como indicadores el cumplimiento de la organización, el número de normas evaluadas, el número de normas en cada estado y el número de brechas pendientes.
- **CA-11.5** Dado una evaluación guardada, cuando se compara con el tablero, entonces los porcentajes y estados coinciden con los de la evaluación y con el cálculo manual.
- **CA-11.6** Dado un gráfico del tablero, cuando un usuario no distingue colores o usa un lector de pantalla, entonces puede conocer los valores, porque cada gráfico tiene sus valores escritos o una tabla equivalente, y el estado no se comunica solo con el color (RNF-07).

#### RF-12. Listar las brechas con su acción de mejora

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá listar las brechas, es decir, los ítems evaluados como No cumple o Cumple parcialmente, con su acción de mejora. |
| Módulo | M5 Tablero de estado |
| Prioridad | Media |
| Actores | Administrador y evaluador registran la acción de mejora; todos consultan (ver DP-07) |
| Origen | Guía ESPE: Tabla 2 (RF-12) y Tabla 1 (M5 «lista de brechas pendientes») |
| Justificación | Convierte la evaluación en un plan de mejora para la organización |
| Datos | Respuesta (valor, observación, responsable, acción de mejora); Ítem de verificación; Evaluación |
| Dependencias | RF-07; RN-09 |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-12.1** Dado una evaluación, cuando el usuario abre la lista de brechas, entonces aparecen todos los ítems con NC o P y solo ellos.
- **CA-12.2** Dado una brecha, cuando se muestra, entonces se ven la norma, el código y el enunciado del ítem, su valor (NC o P), el responsable y la acción de mejora.
- **CA-12.3** Dado una brecha, cuando el evaluador escribe o edita su acción de mejora, entonces queda guardada. Una brecha sin acción aparece como «Sin acción definida».
- **CA-12.4** Dado la lista de brechas, cuando el usuario filtra por norma, por proceso o por valor (NC o P), entonces solo ve las brechas que cumplen el filtro.
- **CA-12.5** Dado un ítem que pasa a C o a NA, cuando se vuelve a consultar la lista, entonces ese ítem ya no aparece como brecha.
- **CA-12.6** Dado el tablero de una organización, cuando se compara con la lista de brechas, entonces el número de brechas pendientes coincide.

**Notas del analista**

- La «acción de mejora» no está en la entidad Respuesta de la Tabla 5. Se agrega como atributo nuevo (RD-07) y se justifica en el diagrama entidad-relación, como permite la sección 4.6 de la guía.

#### RF-14. Guardar el historial de evaluaciones para comparar el avance

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá guardar el historial de evaluaciones de cada organización y norma para comparar el avance en el tiempo. |
| Módulo | M5 Tablero de estado |
| Prioridad | Media |
| Actores | Administrador y evaluador; el consultor consulta (ver DP-07) |
| Origen | Guía ESPE: Tabla 2 (RF-14) y Tabla 5 (Evaluación) |
| Justificación | Permite mostrar la mejora de una organización entre una evaluación y la siguiente |
| Datos | Evaluación (fecha, evaluador, norma, porcentaje, estado); Organización o proyecto |
| Dependencias | RF-06, RF-09, RF-10; RN-10, RN-11 |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-14.1** Dado una organización con una evaluación finalizada de una norma, cuando se crea una evaluación nueva de esa norma, entonces la anterior se conserva sin cambios.
- **CA-14.2** Dado una organización y una norma, cuando el usuario abre el historial, entonces ve sus evaluaciones ordenadas por fecha, con evaluador, cumplimiento y estado.
- **CA-14.3** Dado dos evaluaciones de la misma organización y norma, cuando el usuario las compara, entonces ve la diferencia de cumplimiento, el cambio de estado y el número de ítems de cada valor en ambas.
- **CA-14.4** Dado un historial guardado, cuando el usuario cierra el sistema y lo vuelve a abrir, entonces el historial sigue completo (RNF-02).
- **CA-14.5** Dado una evaluación finalizada, cuando se consulta en el historial, entonces muestra sus respuestas y evidencias tal como quedaron al finalizarla.

**Notas del analista**

- El historial podrá mostrar también un gráfico de la evolución del cumplimiento. No es obligatorio para aceptar el requisito.

### 3.5 M6 Reportes y M7 Administración

#### RF-13. Exportar reportes de estado a PDF o a hoja de cálculo

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá exportar el estado de cada norma evaluada a un archivo PDF o de hoja de cálculo, con su fecha y su responsable. |
| Módulo | M6 Reportes |
| Prioridad | Media. Completa la calificación máxima |
| Actores | Administrador y evaluador; el consultor según DP-07 |
| Origen | Guía ESPE: Tabla 2 (RF-13), Tabla 1 (M6) y Tabla 9 (entregable 6) |
| Justificación | El criterio «Reportes y administración (M6, M7)» de la rúbrica (10 %) exige exportar reportes. El entregable 6 es un reporte generado por el propio sistema |
| Datos | Organización o proyecto; Evaluación; Respuesta; Usuario |
| Dependencias | RF-09 a RF-12 |
| Método de verificación | Prueba e inspección del archivo generado |
| Estado | Validado |

**Criterios de aceptación**

- **CA-13.1** Dado una evaluación, cuando el usuario elige exportar, entonces el sistema genera el reporte en PDF o en hoja de cálculo (XLSX). Al menos uno de los dos formatos es obligatorio.
- **CA-13.2** Dado un reporte de una evaluación, cuando se abre, entonces contiene: la organización (nombre, número de personas y perfil objetivo), la norma (código y título), la fecha de la evaluación, el evaluador, el cumplimiento, el estado, el cumplimiento por proceso cuando corresponda y la lista de brechas con su acción de mejora.
- **CA-13.3** Dado un reporte, cuando se abre, entonces indica la fecha en que se generó y el usuario que lo generó.
- **CA-13.4** Dado una organización, cuando el usuario exporta su reporte consolidado, entonces obtiene el estado de cada norma evaluada y el cumplimiento de la organización.
- **CA-13.5** Dado un reporte generado, cuando se compara con el tablero, entonces los porcentajes, estados y brechas coinciden.
- **CA-13.6** Dado un archivo exportado, cuando se abre con los programas indicados en RI-09, entonces se abre sin errores. Su nombre incluye la organización, la norma y la fecha.
- **CA-13.7** Dado un reporte, cuando se revisa, entonces incluye el aviso de que los estados son una convención académica (CA-10.6).

**Notas del analista**

- El reporte se genera a partir de los datos guardados, nunca de valores escritos a mano. Así el entregable 6 demuestra que el sistema funciona.

#### RF-15. Administrar normas, apartados, ítems y usuarios con control de acceso por rol

| Atributo | Valor |
|---|---|
| Descripción | El sistema deberá permitir al administrador registrar, editar y eliminar familias, normas, apartados, ítems y usuarios, y limitar cada función según el rol del usuario. |
| Módulo | M7 Administración |
| Prioridad | Media. Completa la calificación máxima |
| Actores | Administrador |
| Origen | Guía ESPE: Tabla 2 (RF-15), Tabla 1 (M7), sección 4.1 (extensibilidad) y RNF-03 |
| Justificación | El criterio «Reportes y administración (M6, M7)» de la rúbrica (10 %) exige gestionar contenido y usuarios por rol. La sección 4.1 exige incorporar otras familias sin modificar el código |
| Datos | Familia; Norma; Apartado; Ítem de verificación; Usuario (nombre, correo, rol, contraseña cifrada) |
| Dependencias | RNF-03; RES-03; RD-07, RD-08 |
| Método de verificación | Prueba |
| Estado | Validado |

**Criterios de aceptación**

- **CA-15.1** Dado un administrador, cuando registra, edita o elimina una norma (con los campos de su ficha, su enlace y su tipo de acceso), un apartado o un ítem, entonces el cambio queda guardado.
- **CA-15.2** Dado un cambio de contenido hecho por el administrador, cuando cualquier usuario vuelve a abrir la pantalla correspondiente, entonces ve el cambio sin que se haya modificado ni recompilado el código.
- **CA-15.3** Dado un administrador, cuando registra una familia nueva (por ejemplo, ISO 9001) con al menos una norma, un apartado y un ítem, entonces la familia aparece en la biblioteca y su norma se puede evaluar.
- **CA-15.4** Dado un administrador, cuando registra un usuario con nombre, correo, rol y contraseña inicial, entonces el usuario puede iniciar sesión con el rol asignado.
- **CA-15.5** Dado un administrador, cuando cambia el rol de un usuario o lo desactiva, entonces el cambio rige desde el siguiente inicio de sesión de ese usuario, y un usuario desactivado ya no puede entrar.
- **CA-15.6** Dado un evaluador o un consultor, cuando intenta usar una función de administración, incluso escribiendo directamente su dirección, entonces el sistema la rechaza (RNF-03).
- **CA-15.7** Dado una norma, un apartado o un ítem que ya tiene respuestas en alguna evaluación, cuando el administrador intenta eliminarlo, entonces el sistema no lo permite y ofrece desactivarlo, para conservar el historial.
- **CA-15.8** Dado el registro de un ítem o de una norma, cuando su código ya existe dentro de la misma norma o familia, o falta un campo obligatorio, entonces el sistema no lo guarda e indica el motivo.
- **CA-15.9** Dado que solo queda un administrador activo, cuando se intenta eliminarlo, desactivarlo o cambiarle el rol, entonces el sistema no lo permite.

**Notas del analista**

- Un usuario que ya hizo evaluaciones se desactiva en lugar de eliminarse, para que el historial conserve quién evaluó.
- Si el administrador agrega o quita ítems de una norma, las evaluaciones finalizadas conservan su resultado (RN-11). Las evaluaciones en curso se recalculan con la lista actual.
- El inicio de sesión y el almacenamiento cifrado de contraseñas se especifican en RNF-03.

---

## 4. Reglas de negocio (RN)

Las reglas RN-01 a RN-04 y RN-09 reproducen lo que establece la guía ESPE. Las demás resuelven casos que la guía no define; son propuestas del analista que el cliente aceptó en la validación (DP, sección 9).

| ID | Regla | Origen |
|---|---|---|
| RN-01 | **Valores de respuesta.** Cada ítem de una evaluación toma uno de cuatro valores: C (Cumple), P (Cumple parcialmente), NC (No cumple) o NA (No aplica). Mientras no tenga valor, el ítem está «Sin responder», que no es un valor de respuesta. Se llama **ítem evaluado** al que tiene C, P o NC. | Guía ESPE: Tabla 1 (M4), Tabla 5 |
| RN-02 | **Peso de cada valor.** C vale 1; P vale 0,5; NC vale 0; NA se excluye del cálculo. | Guía ESPE, 4.5 |
| RN-03 | **Cumplimiento de una norma:** `Cumplimiento (%) = [(C + 0,5 × P) / (T − NA)] × 100`, donde C es el número de ítems que cumplen, P los que cumplen parcialmente, T el total de ítems de la norma y NA los que no aplican. | Guía ESPE, 4.5 |
| RN-04 | **Estado de aplicación** según la Tabla 4 (ver tabla siguiente). Se asigna automáticamente a partir del cumplimiento. | Guía ESPE, 4.5 y Tabla 4 |
| RN-05 | **Aplicación de los rangos.** El estado se asigna con el valor exacto del cumplimiento, sin redondear, usando intervalos continuos: más de 0 % y menos de 40 % → En inicio; desde 40 % y menos de 80 % → En progreso; desde 80 % y menos de 100 % → Casi conforme; exactamente 100 % → Conforme, salvo lo indicado en RN-06 sobre las evidencias. El porcentaje se muestra con un decimal. | Propuesta aceptada por el CL (DP-06) |
| RN-06 | **Casos especiales** (ver tabla siguiente). | Propuesta aceptada por el CL (DP-02 a DP-05) |
| RN-07 | **Cumplimiento por proceso.** Se aplica la fórmula de RN-03 solo a los ítems cuyos apartados pertenecen a ese proceso (por ejemplo, GP o IS). | Guía ESPE, RF-09 |
| RN-08 | **Cumplimiento por organización.** Es el promedio simple de los porcentajes de las normas evaluadas de la organización, tomando la evaluación más reciente de cada norma. Se excluyen las normas sin ítems evaluados y las que no tienen ítems aplicables. La organización no recibe un estado de la Tabla 4; el tablero muestra cuántas de sus normas hay en cada estado. | Propuesta aceptada por el CL (DP-09) |
| RN-09 | **Brecha.** Es todo ítem evaluado como NC o P. Cada brecha puede tener una acción de mejora. | Guía ESPE, RF-12 |
| RN-10 | **Recálculo.** El cumplimiento y el estado se recalculan cada vez que cambia una respuesta o una evidencia, y se guardan en la evaluación junto con su fecha. | Guía ESPE: Tabla 5 (Evaluación: porcentaje, estado) |
| RN-11 | **Ciclo de una evaluación.** Una evaluación está «En curso» o «Finalizada». Una evaluación finalizada es de solo lectura; el avance posterior se registra en una evaluación nueva. | Propuesta aceptada por el CL (DP-08) |

**Estados de aplicación (Tabla 4 de la guía ESPE)**

| Rango de cumplimiento | Estado | Interpretación |
|---|---|---|
| 0 % (sin ítems evaluados) | No iniciado | La organización aún no ha revisado la norma |
| 1 % a 39 % | En inicio | Existen prácticas aisladas; se requiere un plan de implantación |
| 40 % a 79 % | En progreso | La mayoría de las prácticas está en marcha; persisten brechas relevantes |
| 80 % a 99 % | Casi conforme | Faltan ajustes menores antes de una evaluación formal |
| 100 % | Conforme | Todos los ítems aplicables se cumplen con evidencia; listo para evaluación o auditoría |

Los rangos son una convención académica de la actividad y no sustituyen el dictamen de un organismo certificador acreditado.

**Casos especiales (RN-06)**

| Caso | Tratamiento propuesto | Decisión |
|---|---|---|
| Ningún ítem evaluado, pero con ítems aplicables (todos sin responder, o algunos NA y el resto sin responder) | 0 % y estado «No iniciado», como indica la Tabla 4 | Guía ESPE |
| Ítems sin responder en una evaluación con otros ya evaluados | Siguen contando en T, como indica la fórmula, y por tanto valen 0. El sistema muestra cuántos faltan por responder | DP-04 |
| Todos los ítems son NA (T − NA = 0) | No se divide. El cumplimiento se muestra como «—» con la etiqueta «Sin ítems aplicables», y la norma no entra en el promedio de la organización | DP-02 |
| Hay ítems evaluados y el resultado es 0 % (todos NC) | Estado «En inicio»: la norma ya fue revisada, así que no corresponde «No iniciado» | DP-03 |
| 100 %, pero algún ítem C no tiene evidencia | Estado «Casi conforme», con el aviso «Faltan evidencias en N ítems». Solo pasa a «Conforme» cuando todos los ítems C tienen al menos una evidencia | DP-05 |

**Por qué los intervalos continuos (RN-05):** si el porcentaje se redondeara antes de asignar el estado, un 99,6 % pasaría a 100 % y la norma aparecería «Conforme» sin que todos sus ítems se cumplan. Con intervalos sobre el valor exacto, cada porcentaje tiene un solo estado y «Conforme» exige el 100 % real.

---

## 5. Requisitos de datos y contenido (RD)

### RD-01. Contenido mínimo: las 14 partes de la Tabla 6

El sistema deberá incluir, como mínimo, las 14 partes individuales de la Tabla 6 de la guía ESPE. La última fila de esa tabla agrupa 5-6-1 y 5-6-2, pero son dos partes y cada una tiene su propia ficha y su propia lista.

| N.º | Parte | Título resumido | Edición (guía ESPE) | Tipo de documento | Acceso (guía ESPE) |
|---:|---|---|---|---|---|
| 1 | 29110-1-1 | Visión general | 2024 | Visión general | Gratuito |
| 2 | 29110-1-2 | Vocabulario | 2024 | Visión general | Catálogo ISO |
| 3 | 29110-2-1 | Marco y taxonomía de perfiles | 2015 | Perfiles | Catálogo ISO |
| 4 | 29110-4-1 | Especificaciones de perfiles de software | 2018 | Perfiles | Catálogo ISO |
| 5 | 29110-3-1 | Guía de evaluación | 2020 | Evaluación y certificación | Verificar |
| 6 | 29110-3-2 | Esquema de certificación de conformidad | 2018 + Amd 1:2025 | Evaluación y certificación | Catálogo ISO |
| 7 | 29110-5-1-1 | Guía del Perfil de Entrada | 2012 | Guías | Verificar |
| 8 | 29110-5-1-2 | Guía del Perfil Básico | 2011 | Guías | Verificar |
| 9 | 29110-5-1-3 | Guía del Perfil Intermedio | 2017 | Guías | Verificar |
| 10 | 29110-5-1-4 | Guía del Perfil Avanzado | 2018 | Guías | Verificar |
| 11 | 29110-5-3 | Guía de prestación de servicios | 2018 | Guías | Verificar |
| 12 | 29110-5-4 | Guía de desarrollo ágil | 2025 | Guías | Catálogo ISO |
| 13 | 29110-5-6-1 | Ingeniería de sistemas: Perfil de Entrada | 2015 | Guías | Verificar |
| 14 | 29110-5-6-2 | Ingeniería de sistemas: Perfil Básico | 2014 | Guías | Verificar |

**Criterios de aceptación**

- **CA-RD01.1** Dado el contenido cargado, cuando se revisa la biblioteca, entonces están las 14 partes con su código, título, edición y tipo de documento.
- **CA-RD01.2** Dado una parte marcada «Verificar» o «Catálogo ISO» en la guía, cuando se carga su ficha, entonces su tipo de acceso ya está resuelto como gratuito, de pago o institucional, según lo comprobado en la fuente oficial y registrado en `docs/catalogo/fuentes.md`.

### RD-02. Campos de cada ficha

Cada ficha deberá registrar los siguientes datos. Todos son obligatorios para las 14 partes del contenido mínimo.

| Campo | Contenido | Origen |
|---|---|---|
| Código | Por ejemplo, 29110-5-1-2 | Tabla 1 (M2), Tabla 5 |
| Título | Título de la parte | Tabla 1 (M2), Tabla 5 |
| Edición | Año de la edición (y enmienda, si existe) | Tabla 1 (M2), Tabla 5 |
| Tipo de documento | Visión general, Perfiles, Evaluación y certificación, o Guías | RF-01, Tabla 5 |
| Propósito | Para qué sirve la parte | Tabla 1 (M2) |
| Introducción | Texto propio del equipo | RF-02, Tabla 5 |
| Audiencia | A quién se dirige | Tabla 1 (M2), Tabla 5 |
| Perfiles relacionados | Perfiles a los que aplica | Tabla 1 (M2) |
| Contenido principal | Estructura o temas que se pudieron verificar | Tabla 1 (M2) |
| Normas vinculadas | Partes u otras normas con las que se relaciona | Tabla 1 (M2) |
| Enlace oficial | URL del documento o de su ficha oficial | Tabla 5, sección 4.7 |
| Tipo de acceso | Gratuito, de pago o institucional | Tabla 5, sección 4.7 |
| Fuentes | Referencia de cada fuente consultada, con URL cuando exista | RF-02, sección 5 |
| Fecha de consulta | Fecha en que se consultó la fuente oficial | Sección 4.7 (verificar cada enlace); plantilla de fichas del equipo |
| Base de la información | «Texto completo consultado» o «Resumen público» | Propuesta del analista |

**Criterios de aceptación**

- **CA-RD02.1** Dado cualquiera de las 14 fichas, cuando el AN la inspecciona, entonces tiene todos los campos de la tabla completos.
- **CA-RD02.2** Dado una ficha de una parte de pago sin acceso al texto completo, cuando se muestra, entonces su campo «Base de la información» indica «Resumen público», para que el usuario sepa el alcance del contenido.

### RD-03. Origen y calidad del contenido

- **RD-03.1** Las fichas y las listas se redactan en `docs/catalogo/`, una por parte, a partir de la plantilla del equipo, y se cargan en el sistema solo después de su revisión.
- **RD-03.2** Cada introducción es una paráfrasis propia y cita al menos una fuente (RES-05).
- **RD-03.3** Ninguna ficha ni lista atribuye a una norma cláusulas o tareas que no se consultaron en una fuente autorizada.

### RD-04. Lista de verificación de cada parte

- **RD-04.1** Cada una de las 14 partes tiene su propia lista de verificación.
- **RD-04.2** Las listas de las partes distintas de 29110-5-1-2 tienen **al menos cinco ítems**.
- **RD-04.3** En las guías de gestión e ingeniería, los ítems se derivan de las tareas de cada actividad. En las partes de visión general, vocabulario y certificación, los ítems verifican que la organización conoce y prepara lo que la parte establece.

Origen: guía ESPE, sección 6.

### RD-05. Lista de verificación de 29110-5-1-2 (Perfil Básico)

- **RD-05.1** La lista de 29110-5-1-2 incluye **todas las tareas** de los procesos de Gestión del Proyecto (GP) e Implementación de Software (IS) de la norma.
- **RD-05.2** Parte de los 13 ítems mínimos de la Tabla 7 de la guía ESPE y los completa con las tareas restantes.
- **RD-05.3** Cada ítem se ubica en su proceso (GP o IS) y en su actividad (GP.1 a GP.4, IS.1 a IS.6), con la evidencia esperada y el rol responsable.

Origen: guía ESPE, sección 6 y Tabla 7.

### RD-06. Atributos de apartados e ítems

| Entidad | Atributo | Regla |
|---|---|---|
| Apartado | Código | Único dentro de la norma; por ejemplo, GP.1 |
| Apartado | Nombre | Obligatorio |
| Apartado | Orden | Define la posición en la lista |
| Apartado | Proceso | Proceso al que pertenece (por ejemplo, GP o IS), si la norma tiene procesos. Necesario para RF-06 y RN-07 |
| Ítem | Código | Único dentro de la norma; por ejemplo, GP.1.1 o 29110-3-1-01 |
| Ítem | Enunciado | Pregunta o afirmación verificable |
| Ítem | Producto o evidencia esperada | Lo que la organización debería poder mostrar |
| Ítem | Rol responsable | Rol del Perfil Básico u otro rol de la norma |
| Ítem | Fuente y sección | Sección de la norma o «resumen público» |

### RD-07. Modelo de datos

El modelo de datos deberá contener, como mínimo, las entidades de la Tabla 5 de la guía ESPE. Los atributos que se agregan se justifican aquí y en el diagrama entidad-relación del informe técnico, como permite la sección 4.6.

| Entidad (Tabla 5) | Atributos de la guía | Atributos que se agregan | Motivo |
|---|---|---|---|
| Familia | id, nombre, descripción | — | — |
| Norma (parte) | id, código, título, edición, tipo, audiencia, introducción, enlace oficial, tipo de acceso | propósito, perfiles relacionados, contenido principal, normas vinculadas, fuentes, fecha de consulta, base de la información, activa | Campos de la ficha (M2, RD-02) y desactivación (CA-15.7) |
| Apartado | id, código, nombre, orden | proceso, activo | Cálculo por proceso (RN-07) y desactivación |
| Ítem de verificación | id, código, enunciado, producto esperado, rol responsable | fuente y sección, activo | Trazabilidad del contenido (RD-03) y desactivación |
| Organización o proyecto | id, nombre, número de personas, perfil objetivo | — | — |
| Evaluación | id, fecha, evaluador, norma, porcentaje, estado | organización, estado del ciclo (en curso o finalizada) | Une organización y norma (Tabla 5) y ciclo de RN-11 |
| Respuesta | id, ítem, valor, observación, responsable, fecha | acción de mejora | Brechas (RF-12) |
| Evidencia | id, tipo, ruta, descripción | — | — |
| Usuario | id, nombre, correo, rol, contraseña cifrada | activo | Desactivación en lugar de eliminación (RF-15) |

### RD-08. Extensibilidad

- **RD-08.1** Las familias, normas, tipos de documento, apartados, ítems y perfiles son datos, no valores escritos en el código.
- **RD-08.2** Una familia nueva (por ejemplo, ISO 9001) se incorpora registrando su contenido desde M7, sin modificar el código fuente (CA-15.3).

Origen: guía ESPE, sección 4.1.

### RD-09. Datos de ejemplo y de prueba

- **RD-09.1** El sistema incluye una organización de ejemplo, con al menos una evaluación completa, para generar el reporte del entregable 6.
- **RD-09.2** Existen cuentas de prueba para los tres roles. La cuenta para el docente se entrega por un canal privado y no se publica en el repositorio.
- **RD-09.3** Los datos de ejemplo son ficticios: no contienen datos personales reales (RES-08).

Origen: guía ESPE, Tabla 8 (semana 3) y Tabla 9 (entregables 2 y 6).

---

## 6. Requisitos de interfaz (RI)

### 6.1 Interfaz de usuario

| ID | Requisito | Criterio de aceptación |
|---|---|---|
| RI-01 | La interfaz está en español | Todos los textos, botones y mensajes están en español. Los títulos oficiales de las normas pueden mostrarse en su idioma original |
| RI-02 | Hay un menú de navegación permanente con las secciones permitidas para el rol del usuario | Desde cualquier pantalla se llega a Biblioteca, Mapa, Organizaciones, Tablero, Reportes y Administración en un clic. Cada rol ve solo las opciones que puede usar (sección 2.2) |
| RI-03 | El usuario sabe siempre con qué cuenta está | Se muestran el nombre y el rol del usuario en sesión, y la opción para cerrar sesión |
| RI-04 | El sistema informa el resultado de cada acción | Al guardar se muestra una confirmación; ante un error se indica qué falló y cómo corregirlo |
| RI-05 | Las acciones que borran información piden confirmación | Antes de eliminar una evidencia, un contenido o un usuario, el sistema pide confirmar y explica qué se perderá |
| RI-06 | La interfaz se usa en un navegador de escritorio | Las pantallas se ven completas y se usan sin desplazamiento horizontal en una resolución de 1366 × 768 o mayor. No se exige diseño para teléfonos |
| RI-07 | El sistema funciona en los navegadores habituales | Se prueban todas las funciones en Google Chrome y Microsoft Edge, en su versión vigente |

### 6.2 Interfaces externas

| ID | Interfaz | Requisito | Criterio de aceptación |
|---|---|---|---|
| RI-08 | Fuentes oficiales | El sistema solo enlaza a las fuentes oficiales; no las incrusta ni las copia | Los enlaces usan `https`, se abren en una pestaña nueva y ningún documento ISO se muestra dentro del sistema (RES-04) |
| RI-09 | Archivos exportados | Los reportes se generan en formatos estándar | El PDF se abre en Adobe Acrobat Reader y en el visor de PDF de Chrome y Edge; la hoja de cálculo (XLSX) se abre en Microsoft Excel y en LibreOffice Calc (RF-13) |
| RI-10 | Archivos de evidencia | El usuario sube evidencias desde su equipo | Se seleccionan con el explorador de archivos del sistema operativo, con los formatos y el tamaño de CA-08.2 |

---

## 7. Requisitos no funcionales (RNF)

Los identificadores, atributos y criterios RNF-01 a RNF-07 son los de la guía ESPE (Tabla 3). Cada uno se completa con las condiciones en que se mide, para que la prueba sea repetible.

#### RNF-01. Usabilidad: marcar un ítem en menos de tres clics

| Atributo | Valor |
|---|---|
| Criterio de la guía | Un usuario nuevo marca un ítem de la lista de verificación en menos de tres clics desde la ficha de la norma |
| Umbral | Dos clics como máximo |
| Condiciones de medición | El evaluador tiene sesión iniciada y una organización activa con evaluación en curso de esa norma. El conteo empieza con la ficha abierta y termina cuando el valor del ítem queda guardado |
| Método de verificación | Prueba con usuarios |
| Responsable de la prueba | Jerson |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF01.1** Dado al menos dos personas que no hayan usado antes el sistema, cuando cada una marca un ítem partiendo de la ficha, entonces lo logra en dos clics como máximo y sin ayuda.
- **CA-RNF01.2** Dado la prueba anterior, cuando termina, entonces queda registrado el número de clics de cada persona y sus observaciones.

**Notas del analista**

- El diseño necesita la «organización activa» descrita en la nota de RF-07: un clic abre la lista desde la ficha y otro marca el ítem.

#### RNF-02. Persistencia de las evaluaciones

| Atributo | Valor |
|---|---|
| Criterio de la guía | Las evaluaciones se conservan al cerrar y volver a abrir el sistema (base de datos o archivo estructurado) |
| Umbral | Ningún dato perdido |
| Condiciones de medición | Versión desplegada. Se cierra por completo el navegador entre el registro y la comprobación |
| Método de verificación | Prueba |
| Responsable de la prueba | Jerson |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF02.1** Dado una evaluación con ítems en los cuatro valores, evidencias de tipo archivo y enlace, observaciones, responsables y fechas, cuando el usuario cierra el navegador y vuelve a entrar, entonces todos los datos y archivos siguen iguales.
- **CA-RNF02.2** Dado una evaluación guardada, cuando el mismo usuario entra desde otro equipo o navegador, entonces ve la misma evaluación.
- **CA-RNF02.3** Dado un cambio de contenido hecho en M7, cuando se cierra y se vuelve a abrir el sistema, entonces el cambio se conserva.

**Notas del analista**

- CA-RNF02.2 es necesario porque el docente revisará el sistema desde su propio equipo con un usuario de prueba (entregable 2). Por eso los datos no pueden guardarse solo en el navegador de cada usuario; deben estar en un almacenamiento compartido (DEP-02).

#### RNF-03. Seguridad: autenticación y control de acceso por rol

| Atributo | Valor |
|---|---|
| Criterio de la guía | Acceso con usuario y contraseña cifrada; los roles limitan quién edita contenido y quién solo consulta |
| Umbral | Ninguna acción permitida fuera de la matriz de permisos (sección 2.2); ninguna contraseña legible |
| Condiciones de medición | Versión desplegada, con una cuenta de cada rol |
| Método de verificación | Prueba e inspección |
| Responsable de la prueba | Ariel y Jerson |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF03.1** Dado un usuario registrado, cuando ingresa su correo y su contraseña correctos, entonces entra al sistema con su rol.
- **CA-RNF03.2** Dado un correo o una contraseña incorrectos, cuando se intenta entrar, entonces el sistema lo rechaza con un mensaje que no revela cuál de los dos falló.
- **CA-RNF03.3** Dado el almacenamiento de usuarios, cuando se inspecciona, entonces las contraseñas están guardadas con un algoritmo de hash con sal diseñado para contraseñas (por ejemplo, bcrypt, o el que gestione el servicio de autenticación elegido), nunca en texto legible.
- **CA-RNF03.4** Dado una cuenta de cada rol, cuando cada una intenta las operaciones de la matriz de permisos, entonces solo logra las permitidas.
- **CA-RNF03.5** Dado un consultor o un evaluador, cuando intenta una operación no permitida directamente contra el servicio de datos (sin usar la pantalla), entonces el servicio la rechaza.
- **CA-RNF03.6** Dado un usuario en sesión, cuando elige cerrar sesión, entonces ya no puede usar el sistema hasta volver a entrar.
- **CA-RNF03.7** Dado el repositorio, cuando se inspecciona, entonces no contiene contraseñas, claves ni tokens (RES-08).

#### RNF-04. Rendimiento: ficha y lista en menos de dos segundos

| Atributo | Valor |
|---|---|
| Criterio de la guía | La ficha de una norma y su lista de verificación cargan en menos de dos segundos en un equipo de laboratorio |
| Umbral | Menos de 2 segundos en cada medición |
| Condiciones de medición | Equipo del laboratorio de la universidad, versión desplegada, navegador Chrome, aplicación ya abierta y sesión iniciada. Se mide desde el clic hasta que el contenido está completo en pantalla. Se usa la lista más larga, la de 29110-5-1-2 |
| Método de verificación | Prueba (5 mediciones de la ficha y 5 de la lista) |
| Responsable de la prueba | Jerson |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF04.1** Dado las condiciones de medición, cuando se abre la ficha de 29110-5-1-2 cinco veces, entonces cada carga tarda menos de 2 segundos.
- **CA-RNF04.2** Dado las condiciones de medición, cuando se abre la lista de verificación de 29110-5-1-2 cinco veces, entonces cada carga tarda menos de 2 segundos.
- **CA-RNF04.3** Dado las mediciones, cuando terminan, entonces quedan registrados el equipo, el navegador, la versión y los tiempos obtenidos.

**Notas del analista**

- El criterio de la guía se refiere a la ficha y a la lista, no a la primera descarga de la aplicación. Ese tiempo inicial se mide y se registra aparte, como dato informativo.

#### RNF-05. Mantenibilidad

| Atributo | Valor |
|---|---|
| Criterio de la guía | Código versionado en Git, con README, instrucciones de instalación y comentarios en los módulos principales |
| Umbral | Todos los criterios de aceptación cumplidos |
| Condiciones de medición | Rama `main` de la versión entregada |
| Método de verificación | Inspección y prueba |
| Responsable de la prueba | Alexander y Ariel |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF05.1** Dado el repositorio, cuando se inspecciona, entonces todo el código está versionado en Git y la versión entregada está identificada.
- **CA-RNF05.2** Dado el README, cuando se lee, entonces describe el sistema, sus requisitos previos, la instalación, la ejecución, las pruebas y la guía de uso.
- **CA-RNF05.3** Dado los módulos principales (catálogo, evaluación, cálculo, autenticación, reportes y administración), cuando se inspeccionan, entonces cada uno tiene comentarios que explican su responsabilidad.
- **CA-RNF05.4** Dado el código, cuando se revisa su organización, entonces las capas de presentación, lógica de negocio y datos están separadas (RES-02).
- **CA-RNF05.5** Dado el código de la versión entregada, cuando se ejecutan el análisis estático y las pruebas automatizadas, entonces el análisis no reporta errores y todas las pruebas pasan.

#### RNF-06. Portabilidad

| Atributo | Valor |
|---|---|
| Criterio de la guía | El sistema se instala y ejecuta siguiendo el manual técnico en un equipo distinto al de desarrollo |
| Umbral | Instalación completa sin ayuda externa al manual |
| Condiciones de medición | Un equipo que no se usó para desarrollar, y una persona del equipo que no programó el sistema |
| Método de verificación | Prueba |
| Responsable de la prueba | Ariel |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF06.1** Dado el manual técnico, cuando la persona lo sigue paso a paso en el otro equipo, entonces logra instalar y ejecutar el sistema sin ayuda adicional.
- **CA-RNF06.2** Dado la instalación realizada, cuando la persona inicia sesión, crea un ítem nuevo desde M7 y lo evalúa, entonces todo funciona igual que en el equipo de desarrollo.
- **CA-RNF06.3** Dado la prueba, cuando termina, entonces quedan registrados los pasos, el tiempo empleado, los problemas encontrados y las correcciones hechas al manual.

#### RNF-07. Accesibilidad

| Atributo | Valor |
|---|---|
| Criterio de la guía | Contraste legible, textos alternativos en imágenes y navegación básica con teclado |
| Umbral | Relación de contraste de al menos 4,5:1 para texto normal y 3:1 para texto grande |
| Condiciones de medición | Versión desplegada, revisando todas las pantallas |
| Método de verificación | Inspección y prueba |
| Responsable de la prueba | Ariel y Jerson |
| Origen | Guía ESPE, Tabla 3 |
| Estado | Validado |

**Criterios de aceptación**

- **CA-RNF07.1** Dado cada pantalla, cuando se mide el contraste entre el texto y su fondo, entonces cumple el umbral.
- **CA-RNF07.2** Dado una imagen, un ícono con significado o un gráfico, cuando un lector de pantalla lo recorre, entonces tiene un texto alternativo que describe su contenido.
- **CA-RNF07.3** Dado un usuario que solo usa el teclado, cuando recorre las pantallas principales (biblioteca, ficha, mapa, lista de verificación y tablero), entonces llega a cada control con Tab, lo activa con Enter o la barra espaciadora y ve en todo momento qué elemento tiene el foco.
- **CA-RNF07.4** Dado cualquier estado o valor mostrado con color, cuando se revisa, entonces también se indica con texto o con un símbolo (CA-11.6).

**Notas del analista**

- En Flutter Web, los textos alternativos y la navegación con lector de pantalla dependen de la información de semántica de cada componente. Debe considerarse desde el diseño.

---

## 8. Cobertura de la Especificación de requisitos (ISO/IEC 29110)

La Guía del Perfil Básico describe qué debe contener una Especificación de requisitos. Esta tabla muestra dónde se cubre cada elemento en este documento.

| Elemento de la Especificación de requisitos | Dónde se cubre |
|---|---|
| Introducción: descripción general del software y su uso en el contexto del cliente | Secciones 1 y 2 |
| Funcionalidad | RF-01 a RF-16; reglas de negocio RN-01 a RN-11 |
| Interfaz de usuario | RI-01 a RI-07; RNF-01 (usabilidad); RNF-07 (accesibilidad) |
| Interfaces externas | RI-08 a RI-10; RF-04 (fuentes oficiales); RF-13 (archivos exportados) |
| Fiabilidad: madurez, tolerancia a fallos y recuperación | RNF-02 (persistencia); CA-09.5 (sin división entre cero); CA-15.7 y CA-15.9 (integridad de datos); RI-04 y RI-05 (errores y confirmaciones); RES-10 (respaldo y restauración) |
| Eficiencia | RNF-04 (rendimiento) |
| Mantenimiento | RNF-05; RES-02, RES-03, RES-07 y RES-09 |
| Portabilidad | RNF-06; RI-06 y RI-07 |
| Restricciones de diseño y construcción | RES-01 a RES-10 |
| Interoperabilidad | RI-08 y RI-09 (enlaces y formatos estándar) |
| Reusabilidad | RD-07 y RD-08 (modelo de datos extensible a otras familias); RES-03 |
| Aspectos legales y regulatorios | RES-04 y RES-05 (derechos de autor y paráfrasis); RES-08 (datos personales); CA-04.5; CA-10.6 (aviso de convención académica) |
| Seguridad | RNF-03; matriz de permisos (sección 2.2) |
| Cada requisito identificado, único y verificable | Identificadores únicos, criterios de aceptación y método de verificación en cada requisito (Anexo A) |

---

## 9. Decisiones pendientes del cliente (DP)

La guía ESPE no define estos casos. Para cada uno, el analista propuso una opción, reflejada en los requisitos y reglas. El 2026-12-06 el CL **aceptó las nueve propuestas sin modificaciones** durante la validación (IS.2.4), con su justificación en `docs/evidencias/IS/validacion_requisitos.md` (PR #19).

| ID | Pregunta | Propuesta del analista | Afecta a | Estado |
|---|---|---|---|---|
| DP-01 | ¿La biblioteca y las fichas (M1–M3) se pueden consultar sin iniciar sesión? | Biblioteca y fichas públicas; organizaciones, evaluaciones y administración requieren sesión con correo y contraseña. Cuentas anteriores conservan acceso hasta su migración. | RF-01 a RF-04, RF-16, RNF-03 | Cambio comunicado por Alexander como decisión de Jerson; pendiente registro directo en acta. Decisión anterior: PR #19. |
| DP-02 | ¿Qué porcentaje y estado se muestran si todos los ítems de una norma son «No aplica» (T − NA = 0)? | No se calcula: se muestra «—» con la etiqueta «Sin ítems aplicables», y la norma no entra en el promedio de la organización | RF-09, RF-10, RN-06 | Aceptada (PR #19) |
| DP-03 | Si hay ítems evaluados pero el resultado es 0 % (todos «No cumple»), ¿el estado es «No iniciado» o «En inicio»? | «En inicio». «No iniciado» queda solo para cuando no hay ítems evaluados, como dice la Tabla 4 | RF-10, RN-06 | Aceptada (PR #19) |
| DP-04 | ¿Los ítems todavía sin responder cuentan dentro de T, o se excluyen del cálculo? | Cuentan en T y valen 0, como indica la fórmula. El sistema muestra cuántos faltan por responder | RF-09, RN-06 | Aceptada (PR #19) |
| DP-05 | ¿El estado «Conforme» exige evidencia adjunta en cada ítem «Cumple»? | Sí. Con 100 % pero sin evidencia completa, el estado es «Casi conforme» con el aviso «Faltan evidencias en N ítems» | RF-08, RF-10, RN-06 | Aceptada (PR #19) |
| DP-06 | ¿Cómo se redondea el porcentaje para asignar el estado? Por ejemplo, 39,5 % cae entre los rangos «1–39» y «40–79». | No se redondea para asignar el estado: se usan intervalos continuos sobre el valor exacto. Solo se redondea a un decimal para mostrarlo | RF-09, RF-10, RN-05 | Aceptada (PR #19) |
| DP-07 | ¿El consultor puede ver el tablero, las brechas y el historial de las evaluaciones, y exportar reportes, o solo consulta la biblioteca? | Sí puede verlos y exportarlos, siempre en solo lectura | RF-11 a RF-14, RF-13 | Aceptada (PR #19) |
| DP-08 | ¿Una evaluación finalizada queda bloqueada (solo lectura), de modo que el avance posterior se registre en una evaluación nueva? | Sí. Así el historial permite comparar el avance real | RF-07, RF-08, RF-14, RN-11 | Aceptada (PR #19) |
| DP-09 | ¿Cómo se calcula el cumplimiento de una organización? La guía da la fórmula por norma, pero no por organización. | Promedio simple de los porcentajes de sus normas evaluadas (evaluación más reciente de cada una), para que una lista larga no pese más que una corta. La organización no recibe estado de la Tabla 4 | RF-09, RF-11, RF-13, RN-08 | Aceptada (PR #19) |

---

## 10. Verificación y validación del documento

| Actividad | Qué se comprueba | Responsable | Resultado y evidencia | Fecha |
|---|---|---|---|---|
| Verificación (IS.2.3) | Requisitos correctos, completos, sin ambigüedad, sin contradicciones, verificables y factibles | Alexander Ñacato (revisión de la PR: factibilidad técnica y verificabilidad) | Aprobada en la PR #9 | 2026-12-06 |
| Validación (IS.2.4) | Los requisitos satisfacen las necesidades del cliente, incluidas las decisiones pendientes de la sección 9 | CL (Jerson Llumiquinga) | Aprobada; DP-01 a DP-09 aceptadas. Registro en `docs/evidencias/IS/validacion_requisitos.md` (PR #19) | 2026-12-06 |
| Línea base | Documento verificado, validado e integrado en `main` mediante PR | GP / LT | Pendiente: integración de la PR #9 en `main` | Pendiente |

---

## Anexo A. Plantilla y convenciones de cada requisito

| Atributo | Contenido |
|---|---|
| ID y nombre | Identificador único y nombre corto. Se conservan los códigos de la guía ESPE |
| Descripción | Una sola capacidad, redactada como «El sistema deberá…» |
| Módulo | M1 a M7 |
| Prioridad | La de la guía ESPE (Alta o Media), indicando si el módulo es indispensable |
| Actores | Roles que usan la función |
| Origen | Tabla o sección de la guía ESPE, o la decisión que lo originó |
| Justificación | Por qué es necesario y qué criterio de la rúbrica sustenta |
| Datos | Entidades y atributos del modelo de datos (Tabla 5) que intervienen |
| Dependencias | Otros requisitos de los que depende |
| Método de verificación | Inspección, análisis, demostración o prueba |
| Estado | Propuesto → Verificado → Validado → Línea base; o Rechazado / Aplazado |
| Criterios de aceptación | Lista CA-xx.n en formato «Dado… cuando… entonces…». Cada uno se puede comprobar con un solo resultado (cumple o no cumple) |

**Métodos de verificación:**

- **Inspección:** revisar visualmente el producto o un documento.
- **Análisis:** comprobar con cálculos, modelos o revisión de código.
- **Demostración:** usar el sistema y observar que hace lo pedido, sin medir.
- **Prueba:** ejecutar un caso con datos definidos y comparar el resultado esperado con el obtenido.

**Palabras clave:** «deberá» indica algo obligatorio; «podrá» indica algo opcional.

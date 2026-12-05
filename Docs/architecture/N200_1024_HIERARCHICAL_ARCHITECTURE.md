AINeuronX N200 — Arquitectura Jerárquica 1024×1024

Documento: N200_1024_HIERARCHICAL_ARCHITECTURE.md
Estado: Propuesta arquitectónica para revisión y aprobación
Proyecto: AINeuronX N200
Tecnología objetivo: ICsprout55 SC9T BASIC SVT
Versión de referencia del PDK: v2-2026.10.28

---

1. Objetivo

Diseñar una arquitectura jerárquica capaz de escalar la malla sistólica AINeuronX N200 desde la configuración funcional validada de 32×32 hasta una configuración objetivo de 1024×1024.

La expansión debe conservar la arquitectura de cálculo aprobada y evitar que el crecimiento del sistema genere una interconexión global impracticable.

El objetivo es alcanzar:

Parámetro| Objetivo
ARRAY_SIZE global| 1024×1024
Total de tiles| 1.048.576
VECTOR_LANES| 4
Ancho de cada vector| 64 bits
Transacciones de validación| 8
Tensión nominal de núcleo| 1.2 V
Frecuencia objetivo| 75 MHz
Periodo objetivo| 13.333 ns

Estos valores son objetivos de arquitectura y validación. No representan resultados físicos medidos.

2. Punto de partida validado

La configuración 32×32 ya superó el workflow funcional correspondiente.

Características verificadas:

- 1.024 tiles.
- Cuatro lanes de 16 bits por vector.
- Canales A y B independientes.
- Propagación de datos entre tiles.
- Handshake mediante valid/ready.
- Retención de resultados bajo backpressure.
- Recuperación del flujo.
- Ocho transacciones.
- Verificación de los 1.024 resultados locales por transacción.

La operación aritmética aprobada es una suma vectorial lane-wise de cuatro valores de 16 bits, con overflow modular de 16 bits y sin saturación.

No se debe describir esta implementación como una matriz de MAC ni como un multiplicador matricial acumulativo.

Regla de preservación: la implementación funcional 32×32 constituye la referencia de regresión. No debe modificarse para introducir la jerarquía sin una justificación técnica y una validación independiente.

3. Arquitectura jerárquica propuesta

La expansión se organizará en tres niveles.

Nivel 1 — Tile

Unidad elemental de cálculo.

- Mantiene la operación aritmética aprobada.
- Recibe los canales A y B.
- Ejecuta el cálculo local.
- Conserva el resultado hasta completar el handshake.
- Reenvía los datos de acuerdo con la arquitectura existente.

Nivel 2 — Cluster 32×32

Cada cluster contiene:

- 32 filas.
- 32 columnas.
- 1.024 tiles.
- Cuatro lanes por vector.

El cluster será una unidad funcional y de verificación independiente.

Se conservará el comportamiento validado de la configuración 32×32 siempre que la integración no requiera alterar su interfaz.

Nivel 3 — Sistema global 1024×1024

La propuesta inicial utiliza:

- 32 clusters en dirección horizontal.
- 32 clusters en dirección vertical.
- 1.024 clusters en total.
- 1.024 tiles por cluster.
- 1.048.576 tiles en total.

La relación matemática es:

32 × 32 clusters = 1.024 clusters

1.024 × 1.024 tiles = 1.048.576 tiles

Esta distribución es una propuesta de partición lógica. La distribución física definitiva deberá determinarse mediante síntesis, estimación de interconexión y análisis de viabilidad.

4. Interconexión entre clusters

La arquitectura actual define canales A y B entre tiles. No existe todavía un protocolo global aprobado entre clusters.

Por tanto, se propone crear una interfaz específica de cluster.

La interfaz deberá contemplar:

- Entrada de datos A.
- Entrada de datos B.
- Salida de datos A.
- Salida de datos B.
- Validación y aceptación independientes.
- Control de backpressure.
- Identificación del cluster.
- Estado de disponibilidad.
- Señales de control y recuperación.

La interfaz deberá conservar la independencia de los canales A y B.

4.1 Topología propuesta

La primera alternativa que se evaluará será una malla jerárquica bidimensional.

Cada cluster se comunicará con sus vecinos mediante enlaces locales.

La arquitectura deberá evitar una conexión directa de cada tile con todos los demás tiles del sistema.

La topología definitiva queda pendiente de comparar en términos de:

- Cantidad de enlaces.
- Fanout.
- Latencia de comunicación.
- Congestión.
- Consumo de interconexión.
- Complejidad de routing.
- Facilidad de partición física.

No se declara todavía una topología global implementada.

5. Direccionamiento

Cada tile deberá poder identificarse dentro del sistema global.

Se propone utilizar:

- "CLUSTER_X"
- "CLUSTER_Y"
- "TILE_X"
- "TILE_Y"

El identificador global del tile se podrá derivar de las coordenadas locales y del cluster.

La propuesta de cálculo es:

"GLOBAL_X = CLUSTER_X * 32 + TILE_X"

"GLOBAL_Y = CLUSTER_Y * 32 + TILE_Y"

"GLOBAL_TILE_ID = GLOBAL_Y * 1024 + GLOBAL_X"

Las coordenadas locales tendrán un rango de 0 a 31 y las coordenadas de cluster también tendrán un rango de 0 a 31.

El ancho definitivo de los identificadores y su representación RTL se establecerán en la especificación de interfaces.

6. Gestión de resultados

La implementación actual genera un resultado local de 64 bits por tile.

Escalar directamente todas las salidas hacia un único nivel superior produciría una interfaz global excesivamente grande.

Para 1.048.576 tiles:

1.048.576 × 64 bits = 67.108.864 bits de resultados locales.

Por esta razón, se propone una jerarquía de recolección de resultados.

6.1 Recolección local

Cada cluster administrará los resultados de sus 1.024 tiles.

6.2 Recolección de cluster

Cada cluster expondrá una interfaz de lectura o transferencia de resultados hacia el nivel superior.

6.3 Recolección global

El sistema superior podrá consultar o transferir resultados por cluster, región o ventana.

La política de almacenamiento, lectura, orden y arbitraje queda pendiente de especificación.

Restricción: no se debe descartar ningún resultado ni introducir una agregación aritmética que cambie la semántica de cálculo aprobada.

7. Flujo de datos

El diseño deberá preservar el comportamiento funcional de los canales A y B.

Se mantendrán las siguientes reglas:

1. A y B son canales independientes.
2. La aceptación de datos se controla mediante valid/ready.
3. El sistema debe soportar backpressure.
4. Los resultados deben permanecer estables mientras no se complete su transferencia.
5. La propagación entre clusters no debe duplicar ni perder transacciones.
6. Cada resultado debe conservar su identificación global.
7. La recuperación de un bloqueo temporal debe permitir continuar el procesamiento.

Las reglas exactas de sincronización entre clusters deberán documentarse en la especificación de interfaces.

8. Estrategia de verificación

No se debe construir inicialmente un único testbench que materialice simultáneamente todos los datos y señales de más de un millón de tiles.

La verificación se realizará por niveles.

Etapa A — Regresión del cluster

Ejecutar la batería funcional ya aprobada para 32×32.

Etapa B — Interfaces entre clusters

Verificar:

- Transferencia A.
- Transferencia B.
- Valid/ready.
- Backpressure.
- Retención de datos.
- Identificación de origen y destino.
- Recuperación.

Etapa C — Integración de grupos

Integrar grupos progresivos de clusters.

La cantidad de clusters se incrementará conforme se validen las interfaces y los recursos de simulación.

Etapa D — Integración global

Verificar el sistema de 1.024 clusters mediante una estrategia escalable.

Se utilizarán modelos de referencia, pruebas por regiones, contadores globales y comprobaciones de integridad de transacciones.

Etapa E — Ocho transacciones

La configuración objetivo deberá demostrar ocho transacciones completas sin pérdida, duplicación ni corrupción de resultados.

La estrategia deberá comprobar que los 1.048.576 resultados esperados por transacción se contabilizan correctamente, sin exigir que todos los datos se almacenen simultáneamente en el testbench.

Etapa F — Regresión

Toda modificación deberá conservar las pruebas aprobadas de:

- Core.
- Tile.
- 2×2.
- 4×4.
- 8×8.
- 16×16.
- 32×32.

9. Objetivos físicos

Los siguientes valores serán utilizados como objetivos iniciales de evaluación:

Parámetro| Objetivo
Core voltage| 1.2 V
Clock frequency| 75 MHz
Clock period| 13.333 ns
Array| 1024×1024
Tiles| 1.048.576
Lanes| 4

El análisis físico deberá contemplar:

- Síntesis RTL.
- Estimación de área.
- Utilización.
- Fanout.
- Distribución de reloj.
- Árbol de reloj.
- Distribución de alimentación.
- Caída de tensión.
- Congestión.
- Timing.
- Consumo estimado.
- Partición física.
- DRC y LVS cuando existan flujos y reglas verificables.

Los valores de tensión y periodo son objetivos. No se considerarán demostrados hasta contar con resultados de las herramientas correspondientes.

10. Viabilidad física y partición

Un millón de tiles representa una escala muy superior a la configuración 32×32.

No se asumirá que el sistema completo puede implementarse en un único die utilizando ICSprout55.

Se deberá evaluar:

1. Viabilidad de implementación monolítica.
2. Partición física en múltiples regiones.
3. Alternativa multi-die o chiplet.
4. Necesidades de memoria y buffers.
5. Interconexión entre regiones.
6. Distribución de alimentación y reloj.

La decisión dependerá de estimaciones y resultados físicos reproducibles.

El PDK ICSprout55 se encuentra en estado preview y sus limitaciones documentadas deberán respetarse. La disponibilidad de vistas de biblioteca no equivale a calificación industrial ni a sign-off de fabricación.

11. Criterios de aceptación

La arquitectura 1024×1024 no se considerará terminada hasta cumplir los siguientes puntos:

- [ ] Arquitectura jerárquica documentada y aprobada.
- [ ] Interfaces de cluster especificadas.
- [ ] Direccionamiento global definido.
- [ ] Gestión de resultados definida.
- [ ] Regresión 32×32 conservada.
- [ ] Interconexión entre clusters verificada.
- [ ] Integración progresiva completada.
- [ ] Ocho transacciones globales verificadas.
- [ ] Integridad de resultados comprobada.
- [ ] Síntesis y estimaciones físicas documentadas.
- [ ] Evaluación de 75 MHz completada.
- [ ] Limitaciones del PDK registradas.
- [ ] Informe de cierre técnico aprobado.

12. Decisiones pendientes de aprobación

Antes de escribir RTL de integración, deberán resolverse estas decisiones:

1. Topología: malla bidimensional de clusters u otra arquitectura de interconexión.
2. Resultados: lectura por ventanas, transferencia secuencial o mecanismo equivalente.
3. Buffers: profundidad y ubicación de buffers entre clusters.
4. Control: mecanismo global de inicio, sincronización y finalización de transacciones.
5. Reset: estrategia de reset global y local.
6. Reloj: distribución global, regional o jerárquica.
7. Partición física: monolítica, multi-región o multi-die.

Estas decisiones no deben convertirse en supuestos ocultos dentro del RTL.

13. Secuencia de desarrollo

El desarrollo se ejecutará en este orden:

1. Aprobar este documento maestro.
2. Especificar la interfaz de cluster.
3. Diseñar el controlador de interconexión.
4. Verificar dos clusters.
5. Verificar grupos de clusters.
6. Integrar progresivamente los 1.024 clusters.
7. Ejecutar las ocho transacciones globales.
8. Realizar síntesis y evaluación física.
9. Evaluar el cumplimiento del objetivo de 75 MHz.
10. Preparar el informe final de cierre N200.

14. Declaración de estado

Este documento establece una arquitectura propuesta para la expansión del AINeuronX N200.

La malla 32×32 está funcionalmente validada según los resultados de regresión disponibles.

La configuración 1024×1024 todavía no está implementada, integrada ni validada.

La frecuencia de 75 MHz, la tensión de 1.2 V y la viabilidad física de la configuración global son objetivos pendientes de demostración.

El proyecto avanzará mediante etapas verificables, sin declarar resultados físicos que no hayan sido medidos.

---

AINeuronX — N200
Arquitectura jerárquica 1024×1024
Documento maestro para revisión y aprobación

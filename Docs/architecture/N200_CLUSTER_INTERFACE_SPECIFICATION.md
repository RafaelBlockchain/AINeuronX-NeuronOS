AINeuronX N200 — Especificación de interfaz entre clusters

Archivo: "N200_CLUSTER_INTERFACE_SPECIFICATION.md"
Estado: Propuesta técnica para revisión
Proyecto: AINeuronX N200
Arquitectura objetivo: 1024×1024
Cluster: 32×32 tiles
Total de clusters: 1.024
Total de tiles: 1.048.576

---

1. Propósito

Definir una interfaz jerárquica estandarizada para comunicar los clusters 32×32 que conformarán la arquitectura global AINeuronX N200 1024×1024.

La interfaz deberá permitir:

- Transferencia independiente de los canales A y B.
- Control de flujo mediante "valid/ready".
- Identificación de clusters de origen y destino.
- Control de backpressure.
- Transferencia de resultados por ventanas.
- Inicio y finalización de transacciones.
- Recuperación controlada.
- Integración y verificación progresivas.

Esta especificación no modifica la implementación funcional del cluster 32×32. Define el contrato de comunicación que deberá implementar una capa de integración.

2. Jerarquía del sistema

La arquitectura propuesta contiene:

Nivel| Cantidad
Tiles por cluster| 1.024
Clusters horizontales| 32
Clusters verticales| 32
Clusters totales| 1.024
Tiles globales| 1.048.576

Cada cluster se identifica mediante dos coordenadas:

- "CLUSTER_X": 0–31.
- "CLUSTER_Y": 0–31.

El identificador lineal de cluster será:

"CLUSTER_ID = CLUSTER_Y * 32 + CLUSTER_X"

El identificador tendrá 10 bits.

3. Direccionamiento global de tiles

Cada tile tendrá coordenadas locales:

- "TILE_X": 0–31.
- "TILE_Y": 0–31.

Las coordenadas globales se calcularán mediante:

"GLOBAL_X = CLUSTER_X * 32 + TILE_X"

"GLOBAL_Y = CLUSTER_Y * 32 + TILE_Y"

El identificador global será:

"GLOBAL_TILE_ID = GLOBAL_Y * 1024 + GLOBAL_X"

El rango será de 0 a 1.048.575.

Por tanto, el identificador global requerirá 20 bits.

La representación propuesta es:

Campo| Ancho
CLUSTER_ID| 10 bits
TILE_X| 5 bits
TILE_Y| 5 bits
GLOBAL_TILE_ID| 20 bits

La conversión entre coordenadas y dirección lineal deberá verificarse con pruebas de límites y casos aleatorios.

4. Contrato de transferencia A

Cada enlace de entrada A utilizará un canal independiente con handshake.

Señales propuestas:

Señal| Ancho| Función
"a_valid"| 1| El emisor presenta un dato válido
"a_ready"| 1| El receptor puede aceptar el dato
"a_data"| 64| Vector de cuatro lanes de 16 bits
"a_src_cluster"| 10| Cluster de origen
"a_dst_cluster"| 10| Cluster de destino
"a_transaction_id"| 8| Identificador de transacción

La transferencia ocurre únicamente cuando:

"a_valid && a_ready"

El emisor deberá mantener estables los datos y metadatos mientras "a_valid" esté activo y "a_ready" permanezca inactivo.

El canal A no dependerá de la aceptación del canal B.

5. Contrato de transferencia B

El canal B tendrá un contrato equivalente, pero independiente.

Señal| Ancho| Función
"b_valid"| 1| El emisor presenta un dato válido
"b_ready"| 1| El receptor puede aceptar el dato
"b_data"| 64| Vector de cuatro lanes de 16 bits
"b_src_cluster"| 10| Cluster de origen
"b_dst_cluster"| 10| Cluster de destino
"b_transaction_id"| 8| Identificador de transacción

La transferencia ocurre únicamente cuando:

"b_valid && b_ready"

La independencia de A y B es obligatoria.

No se permitirá que una condición de backpressure de A bloquee innecesariamente B, ni viceversa.

La sincronización necesaria para alimentar los tiles se resolverá dentro de la lógica de recepción del cluster.

6. Interfaz de control de cluster

Se propone una interfaz de control independiente de los canales de datos.

Señal| Ancho| Función
"cluster_enable"| 1| Habilitación del cluster
"transaction_start"| 1| Inicio de una transacción
"transaction_id"| 8| Identificador de transacción
"transaction_busy"| 1| El cluster está procesando
"transaction_done"| 1| El cluster completó la transacción
"cluster_error"| 1| Existe una condición de error
"cluster_reset"| 1| Reset local del cluster

La lógica global será responsable de coordinar el inicio y de recopilar los estados de finalización.

La señal "transaction_done" deberá indicar finalización real de los resultados y transferencias correspondientes, no solamente que se recibió el último dato de entrada.

La semántica exacta de errores y recuperación se establecerá antes de implementar el controlador global.

7. Interfaz de resultados por ventanas

Cada cluster contiene 1.024 tiles y genera un resultado local de 64 bits por tile.

No se conectarán directamente todos los resultados individuales a un bus global monolítico.

Se propone un mecanismo de lectura por ventanas.

7.1 Señales propuestas

Señal| Ancho| Función
"result_req_valid"| 1| Solicitud de lectura válida
"result_req_ready"| 1| El cluster acepta la solicitud
"result_window_start"| 10| Primer índice local de tile
"result_window_count"| 10| Cantidad de resultados solicitados
"result_rsp_valid"| 1| Resultado disponible
"result_rsp_ready"| 1| Receptor puede aceptar el resultado
"result_data"| 64| Resultado de un tile
"result_tile_id"| 10| Identificador local de tile
"result_transaction_id"| 8| Identificador de transacción
"result_last"| 1| Último resultado de la ventana

El índice local de tile se define como:

"LOCAL_TILE_ID = TILE_Y * 32 + TILE_X"

Rango: 0–1023.

7.2 Reglas de transferencia

1. El solicitante presenta una petición con "result_req_valid".
2. El cluster acepta la petición mediante "result_req_ready".
3. El cluster presenta los resultados solicitados mediante "result_rsp_valid".
4. El receptor acepta cada resultado mediante "result_rsp_ready".
5. El emisor mantiene estables los campos mientras exista backpressure.
6. "result_last" identifica el último resultado de la ventana.
7. Cada resultado conserva el identificador de transacción.

La política de almacenamiento de resultados y la capacidad de atender solicitudes simultáneas deberán definirse en la arquitectura del controlador de resultados.

7.3 Restricción de rango

Las ventanas deberán permanecer dentro del rango de 0 a 1023.

Las solicitudes que excedan el rango deberán rechazarse o generar una respuesta de error definida por el protocolo.

8. Interconexión entre clusters

La topología inicial de evaluación será una malla bidimensional de clusters.

Cada cluster podrá comunicarse con sus vecinos:

- Norte.
- Sur.
- Este.
- Oeste.

Las señales de comunicación deberán conservar los contratos A y B.

La capa de routing será responsable de:

- Seleccionar el enlace de salida.
- Mantener el destino.
- Evitar duplicación de transferencias.
- Respetar backpressure.
- Garantizar transferencia íntegra.
- Evitar bloqueos permanentes.

La política de arbitraje y la prevención de deadlock deberán especificarse antes de desarrollar el router RTL.

No se considera aprobada todavía una implementación concreta de routing.

9. Buffers

Se propone utilizar buffers independientes para los canales A y B.

La profundidad de los buffers no queda fijada en esta versión.

Deberá determinarse mediante análisis de:

- Latencia de enlace.
- Backpressure.
- Tráfico simultáneo.
- Frecuencia objetivo.
- Recursos de memoria disponibles.
- Congestión entre clusters.

La implementación deberá evitar pérdidas de datos cuando un receptor deje de aceptar transferencias.

No se asumirá que los buffers necesarios caben en recursos de memoria existentes sin una evaluación de síntesis.

10. Reloj y reset

10.1 Reloj

Objetivo inicial:

- Frecuencia: 75 MHz.
- Periodo: 13.333 ns.
- Tensión nominal del núcleo: 1.2 V.

La distribución del reloj podrá ser jerárquica, pero deberá conservar una referencia temporal coherente para las transferencias síncronas.

No se define todavía una arquitectura de clock tree.

10.2 Reset

Se propone separar:

- Reset global de sistema.
- Reset local de cluster.

La liberación del reset deberá estar sincronizada con el dominio de reloj correspondiente.

El comportamiento de recuperación durante una transacción activa deberá definirse expresamente.

No se debe introducir un reset local que deje inconsistentes los identificadores o los estados globales de una transacción.

11. Identificación de transacciones

Se propone un identificador de transacción de 8 bits.

El identificador permitirá asociar:

- Datos A.
- Datos B.
- Estado de procesamiento.
- Resultados.
- Respuestas.
- Finalización.

El sistema objetivo deberá completar ocho transacciones de validación.

La política de reutilización del identificador, la concurrencia permitida y el comportamiento ante identificadores repetidos deberán quedar definidos en el controlador global.

No se asumirá que ocho transacciones simultáneas son necesarias: ocho transacciones completadas es el requisito de validación, no una especificación de concurrencia.

12. Verificación de la interfaz

La verificación se realizará en etapas.

Prueba 1 — Canal A

- Transferencia válida.
- Receptor no disponible.
- Retención de datos.
- Aceptación posterior.
- Ausencia de duplicación.

Prueba 2 — Canal B

Los mismos escenarios, de manera independiente.

Prueba 3 — Independencia A/B

- A bloqueado y B disponible.
- B bloqueado y A disponible.
- Ambos disponibles.
- Ambos bloqueados.
- Recuperación independiente.

Prueba 4 — Direccionamiento

Verificar:

- Cluster (0,0).
- Cluster (31,31).
- Tile local (0,0).
- Tile local (31,31).
- Identificador global mínimo.
- Identificador global máximo.
- Casos aleatorios.

Prueba 5 — Resultados por ventanas

- Ventana de un resultado.
- Ventana completa de 1.024 resultados.
- Backpressure durante lectura.
- Lectura interrumpida y recuperación.
- Identificación de último resultado.
- Solicitud fuera de rango.

Prueba 6 — Control

- Inicio.
- Estado busy.
- Finalización.
- Error.
- Reset.
- Recuperación.

Prueba 7 — Dos clusters

Verificar transferencia bidireccional entre dos clusters y conservar la integridad de A y B.

Prueba 8 — Integración progresiva

Ampliar el número de clusters conforme se aprueben las etapas anteriores.

13. Criterios de aceptación

La interfaz no se considerará aprobada para integración RTL hasta cumplir:

- [ ] Contrato A documentado.
- [ ] Contrato B documentado.
- [ ] Independencia de canales verificada.
- [ ] Direccionamiento de 10 bits de cluster verificado.
- [ ] Direccionamiento global de 20 bits verificado.
- [ ] Control de transacciones definido.
- [ ] Protocolo de resultados por ventanas verificado.
- [ ] Backpressure verificado.
- [ ] Estrategia de buffers definida.
- [ ] Reset y recuperación definidos.
- [ ] Comunicación entre dos clusters verificada.
- [ ] Regresión 32×32 conservada.

14. Decisiones que requieren cierre antes del RTL

Los siguientes parámetros quedan pendientes de resultados técnicos:

1. Profundidad de buffers A y B.
2. Política de arbitraje.
3. Prevención de deadlock.
4. Cantidad de ventanas simultáneas.
5. Capacidad de almacenamiento de resultados.
6. Política de concurrencia de transacciones.
7. Estrategia definitiva de reset.
8. Distribución física de reloj.
9. Arquitectura definitiva de routing.

No se deben fijar valores arbitrarios para estos parámetros.

15. Secuencia de implementación

Una vez aprobada esta especificación:

1. Crear el módulo RTL de interfaz de cluster.
2. Crear testbench independiente de interfaz.
3. Verificar canales A y B.
4. Verificar direccionamiento.
5. Verificar lectura de resultados por ventanas.
6. Verificar control y recuperación.
7. Integrar dos clusters.
8. Ejecutar regresión del cluster 32×32.
9. Integrar grupos progresivos.
10. Continuar hacia la arquitectura global 1024×1024.

---

AINeuronX N200
Especificación de interfaz entre clusters
Versión 0.1 — Propuesta para revisión técnica

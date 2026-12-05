AINeuronX N200 — Especificación de interfaz entre clusters

Archivo: "N200_CLUSTER_INTERFACE_SPECIFICATION.md"
Versión: 0.3
Estado: Propuesta técnica revisada
Proyecto: AINeuronX N200
Arquitectura objetivo: 1024×1024
Cluster: 32×32 tiles
Total de clusters: 1.024
Total de tiles: 1.048.576

---

1. Propósito

Definir el contrato de comunicación jerárquica entre los clusters 32×32 que conformarán la arquitectura global AINeuronX N200 1024×1024.

La interfaz contempla:

- Canales A y B independientes.
- Handshake "valid/ready".
- Identificación de origen y destino.
- Identificación de transacciones y secuencias.
- Control de backpressure.
- Transferencia de resultados por ventanas.
- Inicio y seguimiento de transacciones.
- Separación entre cálculo, entrega de resultados y liberación.
- Señalización de errores.
- Recuperación controlada.
- Integración y verificación progresivas.

Esta especificación no modifica el RTL funcional del cluster 32×32. Define el contrato que deberá implementar la capa jerárquica de integración.

2. Jerarquía del sistema

Nivel| Cantidad
Tiles por cluster| 1.024
Clusters horizontales| 32
Clusters verticales| 32
Clusters totales| 1.024
Tiles globales| 1.048.576

Cada cluster se identifica mediante:

- "CLUSTER_X": 0–31.
- "CLUSTER_Y": 0–31.

Identificador lineal:

"CLUSTER_ID = CLUSTER_Y * 32 + CLUSTER_X"

Ancho: 10 bits.

3. Direccionamiento global

Cada tile tendrá coordenadas locales:

- "TILE_X": 0–31.
- "TILE_Y": 0–31.

Coordenadas globales:

"GLOBAL_X = CLUSTER_X * 32 + TILE_X"

"GLOBAL_Y = CLUSTER_Y * 32 + TILE_Y"

Identificador global:

"GLOBAL_TILE_ID = GLOBAL_Y * 1024 + GLOBAL_X"

Rango: 0–1.048.575. Ancho: 20 bits.

Identificador local:

"LOCAL_TILE_ID = TILE_Y * 32 + TILE_X"

Rango: 0–1023. Ancho: 10 bits.

La conversión entre coordenadas e identificadores deberá verificarse en los límites y mediante casos aleatorios.

4. Contrato del canal A

El canal A utiliza handshake independiente.

Señal| Ancho| Función
"a_valid"| 1| Dato disponible
"a_ready"| 1| Receptor disponible
"a_data"| 64| Cuatro lanes de 16 bits
"a_src_cluster"| 10| Cluster de origen
"a_dst_cluster"| 10| Cluster de destino
"a_transaction_id"| 8| Identificador de transacción
"a_sequence_id"| 16| Identificador de posición dentro de la transacción

La transferencia ocurre cuando:

"a_valid && a_ready"

Mientras "a_valid" permanezca activo y "a_ready" esté inactivo, el emisor deberá mantener estables todos los campos del canal.

5. Contrato del canal B

El canal B es independiente del canal A.

Señal| Ancho| Función
"b_valid"| 1| Dato disponible
"b_ready"| 1| Receptor disponible
"b_data"| 64| Cuatro lanes de 16 bits
"b_src_cluster"| 10| Cluster de origen
"b_dst_cluster"| 10| Cluster de destino
"b_transaction_id"| 8| Identificador de transacción
"b_sequence_id"| 16| Identificador de posición dentro de la transacción

La transferencia ocurre cuando:

"b_valid && b_ready"

El emisor mantendrá estables todos los campos durante el backpressure.

La aceptación de un dato A no dependerá de la aceptación de un dato B, ni viceversa.

6. Emparejamiento de A y B

Los canales A y B pueden llegar en ciclos diferentes.

Cada elemento deberá identificarse mediante la combinación:

"(transaction_id, sequence_id)"

Reglas:

1. Los datos A y B correspondientes a una misma operación deberán llevar el mismo "transaction_id".
2. También deberán llevar el mismo "sequence_id".
3. El receptor podrá aceptar A y B independientemente.
4. La lógica de recepción asociará los elementos que tengan ambos identificadores coincidentes.
5. No se ejecutará una operación que requiera ambos operandos hasta disponer de los dos elementos correspondientes.
6. Un dato recibido sin su pareja deberá conservarse hasta que llegue el elemento correspondiente, sujeto a la capacidad de almacenamiento.
7. Los datos duplicados, secuencias inesperadas y datos correspondientes a transacciones desconocidas deberán producir un error de protocolo definido.

En esta versión, cada canal deberá conservar el orden de secuencia dentro de una misma transacción. No se presupone reordenamiento arbitrario.

La profundidad de las colas de recepción y la cantidad de operaciones pendientes todavía deberán dimensionarse.

7. Interfaz de control y ciclo de vida de transacciones

El controlador global coordinará el inicio de las transacciones y recopilará los estados de los clusters.

Señales de control ya contempladas:

Señal| Ancho| Función
"cluster_enable"| 1| Habilitación del cluster
"transaction_start"| 1| Solicitud de inicio
"transaction_id"| 8| Identificador de transacción
"transaction_busy"| 1| Procesamiento activo
"cluster_error"| 1| Error detectado
"cluster_reset"| 1| Reset local

7.1 Tres hitos independientes

El ciclo de vida de una transacción deberá distinguir tres estados.

A. "COMPUTE_DONE"

Indica que el cálculo correspondiente a la transacción terminó.

Solo podrá alcanzarse cuando:

- Todos los elementos A y B requeridos fueron recibidos.
- Todas las operaciones correspondientes fueron procesadas.
- Todos los resultados exigidos fueron generados.
- Los resultados quedaron almacenados de forma válida.
- No quedan operaciones de cálculo pendientes.

Este estado no significa que los resultados ya hayan sido entregados al controlador global.

B. "RESULTS_DRAINED"

Indica que los resultados correspondientes a la transacción fueron entregados y aceptados conforme a los requisitos de lectura establecidos.

Se deberá comprobar que:

- Las transferencias de resultados requeridas fueron aceptadas mediante handshake.
- No quedan respuestas de resultados pendientes.
- No existe una transferencia bloqueada por backpressure.
- No se confunden resultados de transacciones diferentes.

La lectura de una ventana individual no deberá interpretarse automáticamente como finalización de todos los resultados de la transacción.

La política para permitir lecturas parciales, descartar resultados no solicitados o declarar agotado el conjunto completo deberá definirse antes de implementar el almacenamiento definitivo.

C. "TRANSACTION_RELEASED"

Indica que la transacción liberó sus recursos y que su identificador puede volver a utilizarse.

La liberación deberá comprobar que:

- El cálculo terminó.
- Se completó la entrega de resultados exigidos o se ejecutó una política de cancelación o descarte autorizada.
- No existen datos A/B pendientes.
- No existen operaciones pendientes.
- No existen respuestas pendientes.
- Se liberaron los recursos asociados a la transacción.
- El identificador quedó disponible para una nueva asignación.

La liberación no podrá producirse solamente porque "COMPUTE_DONE" esté activo.

7.2 Relación entre los tres estados

La secuencia normal será:

"COMPUTE_DONE → RESULTS_DRAINED → TRANSACTION_RELEASED"

Los tres hitos representan condiciones distintas y no deberán tratarse como señales equivalentes.

El sistema podrá mantener resultados almacenados después de "COMPUTE_DONE", mientras espera solicitudes de lectura.

Un error o una cancelación deberá seguir una ruta diferenciada. Una transacción abortada no podrá declararse como completada satisfactoriamente.

La representación definitiva de estos estados —flags, registros de estado, eventos o combinación de ellos— se definirá durante el diseño RTL.

7.3 Inicio y aceptación de transacciones

"transaction_start" representa la solicitud de inicio, pero todavía deberá definirse el handshake de aceptación y rechazo.

Antes del RTL se deberá establecer:

- Cuándo se considera aceptada una solicitud.
- Cómo se informa un identificador ocupado.
- Cómo se informa falta de recursos.
- Cómo se comunica el estado inicial de la transacción.
- Cómo se diferencia una solicitud rechazada de una transacción abortada.

8. Resultados por ventanas

Cada cluster contiene 1.024 tiles y genera un resultado local de 64 bits por tile.

Los resultados no se conectarán directamente a un bus global monolítico. Se utilizará lectura por ventanas.

8.1 Solicitud de lectura

Señal| Ancho| Función
"result_req_valid"| 1| Solicitud válida
"result_req_ready"| 1| Solicitud aceptada
"result_window_start"| 10| Índice inicial
"result_window_count"| 11| Cantidad solicitada
"result_transaction_id"| 8| Transacción solicitada

"result_window_count" requiere 11 bits porque debe representar valores de 1 a 1.024.

8.2 Respuesta de lectura

Señal| Ancho| Función
"result_rsp_valid"| 1| Resultado o respuesta disponible
"result_rsp_ready"| 1| Receptor disponible
"result_data"| 64| Resultado del tile
"result_tile_id"| 10| Identificador local del tile
"result_rsp_transaction_id"| 8| Identificador de transacción
"result_last"| 1| Último elemento de la ventana satisfactoria
"result_rsp_error"| 1| Respuesta de error
"result_error_code"| 4| Código de error

8.3 Reglas de lectura

1. El solicitante presenta una petición con "result_req_valid".
2. El cluster acepta la petición cuando "result_req_valid && result_req_ready".
3. Una petición aceptada genera una respuesta de datos o una respuesta de error.
4. Cada dato se transfiere mediante "result_rsp_valid && result_rsp_ready".
5. El emisor mantiene estables los campos mientras exista backpressure.
6. "result_last" identifica el último dato de una respuesta de ventana satisfactoria.
7. Cada dato conserva su identificador de transacción.
8. Una respuesta de error no deberá confundirse con un resultado válido.
9. La política de solicitudes simultáneas y la identificación de cada solicitud deberán definirse antes del RTL.

8.4 Validación de rango

Se aplicarán estas reglas:

- "result_window_count" no podrá ser cero.
- "result_window_start" deberá estar entre 0 y 1023.
- La suma de "result_window_start + result_window_count" deberá calcularse con al menos 11 bits.
- La suma deberá ser menor o igual a 1024.
- Una solicitud que incumpla estas condiciones deberá producir una respuesta de error.
- Una solicitud inválida no deberá provocar lecturas fuera de rango ni modificar los resultados almacenados.

8.5 Códigos de error propuestos

Código| Significado
0| Sin error
1| Ventana fuera de rango
2| Cantidad de resultados igual a cero
3| Identificador de transacción desconocido
4| Transacción todavía no disponible para lectura
5| Solicitud no admitida por recursos ocupados
6–15| Reservados

La codificación deberá mantenerse estable durante la implementación y las pruebas.

La semántica del handshake de error, el valor de "result_last" en una respuesta de error y el tratamiento de solicitudes ya aceptadas deberán cerrarse antes del RTL.

9. Ciclo de vida de los identificadores

El identificador de transacción tiene 8 bits y permite representar 256 valores.

Reglas:

1. El controlador global asignará los identificadores.
2. Un identificador no podrá asignarse a una nueva transacción mientras siga existiendo trabajo pendiente asociado al mismo identificador.
3. Un identificador permanecerá reservado mientras existan datos de entrada, operaciones, resultados o respuestas pendientes.
4. La reutilización solamente será válida después de "TRANSACTION_RELEASED".
5. Un identificador desconocido o reutilizado prematuramente deberá generar un error de protocolo.
6. El identificador de secuencia de 16 bits deberá respetar el orden definido dentro de cada transacción.

La cantidad de transacciones simultáneas no queda fijada en esta versión. Se determinará a partir de la capacidad real de buffers, almacenamiento y control.

Las ocho transacciones requeridas para validación representan ocho transacciones completadas, no ocho transacciones simultáneas.

10. Interconexión entre clusters

La topología inicial será una malla bidimensional de clusters.

Cada cluster podrá comunicarse con vecinos:

- Norte.
- Sur.
- Este.
- Oeste.

La capa de routing deberá:

- Seleccionar enlaces de salida.
- Conservar el destino.
- Evitar duplicación de transferencias.
- Respetar backpressure.
- Mantener integridad de datos y metadatos.
- Evitar bloqueos permanentes.
- Gestionar arbitraje entre entradas concurrentes.

10.1 Routing

Se evaluará inicialmente el routing por orden de dimensiones XY:

1. Resolver primero el desplazamiento horizontal.
2. Resolver después el desplazamiento vertical.
3. No utilizar enlaces de wrap-around en la malla inicial.

Esta política constituye una propuesta de partida, no una garantía automática de ausencia de deadlock.

Antes de aprobar el router RTL deberán analizarse las dependencias entre canales, los buffers, el arbitraje y las condiciones de congestión.

La verificación deberá incluir tráfico simultáneo y escenarios de backpressure prolongado.

11. Buffers y almacenamiento

Se utilizarán estructuras independientes para A y B.

También deberán analizarse:

- Colas de emparejamiento A/B.
- Buffers de routing.
- Almacenamiento de resultados.
- Colas de respuestas.
- Metadatos de transacciones activas.
- Recursos necesarios para mantener resultados entre "COMPUTE_DONE" y "TRANSACTION_RELEASED".

La profundidad de cada estructura queda pendiente de dimensionamiento.

No se asumirán capacidades de memoria ni recursos físicos sin una evaluación de síntesis y arquitectura.

12. Reloj y reset

12.1 Reloj

Objetivos iniciales:

- Frecuencia: 75 MHz.
- Periodo: 13.333 ns.
- Tensión nominal del núcleo: 1.2 V.

La distribución del reloj podrá ser jerárquica. La arquitectura definitiva del clock tree queda pendiente de evaluación física.

Estos valores son objetivos de diseño, no resultados de timing sign-off.

12.2 Reset

Se propone separar:

- Reset global de sistema.
- Reset local de cluster.

La liberación del reset deberá sincronizarse con el dominio de reloj correspondiente.

La recuperación durante una transacción activa deberá definir:

- Qué datos pendientes se descartan.
- Cómo se invalidan las operaciones parciales.
- Cómo se notifican los errores.
- Cómo se liberan los identificadores.
- Cómo se evita que resultados antiguos se confundan con una transacción nueva.
- Cómo se actualizan los tres hitos del ciclo de vida.

Un reset local no deberá dejar inconsistentes los estados globales de transacción.

13. Verificación de la interfaz

La verificación se realizará progresivamente.

Prueba 1 — Canal A

- Transferencia válida.
- Backpressure.
- Estabilidad de datos y metadatos.
- Aceptación posterior.
- Ausencia de duplicación.

Prueba 2 — Canal B

Los mismos escenarios de forma independiente.

Prueba 3 — Independencia A/B

- A bloqueado y B disponible.
- B bloqueado y A disponible.
- Ambos disponibles.
- Ambos bloqueados.
- Recuperación independiente.

Prueba 4 — Emparejamiento

- A antes que B.
- B antes que A.
- Coincidencia de transaction ID.
- Coincidencia de sequence ID.
- Identificadores diferentes.
- Datos duplicados.
- Datos incompletos.
- Backpressure en un solo canal.
- Secuencias faltantes e inesperadas.

Prueba 5 — Direccionamiento

- Cluster (0,0).
- Cluster (31,31).
- Tile local (0,0).
- Tile local (31,31).
- Identificador global mínimo.
- Identificador global máximo.
- Casos aleatorios.

Prueba 6 — Resultados por ventanas

- Una unidad.
- Ventana completa de 1.024 resultados.
- Inicio y final de rango.
- Cantidad cero.
- Solicitud fuera de rango.
- Backpressure durante lectura.
- Identificación del último resultado.
- Respuesta de error.
- Solicitudes simultáneas, una vez definida su política.

Prueba 7 — Ciclo de vida de transacciones

- Asignación.
- Inicio y aceptación.
- Procesamiento.
- "COMPUTE_DONE".
- Lectura de resultados.
- "RESULTS_DRAINED".
- "TRANSACTION_RELEASED".
- Reutilización válida.
- Reutilización prematura.
- Identificador desconocido.
- Cancelación y recuperación.

Prueba 8 — Control y reset

- Inicio.
- Estado busy.
- Fin del cálculo.
- Entrega de resultados.
- Liberación.
- Error.
- Reset global.
- Reset local.
- Recuperación.

Prueba 9 — Routing entre dos clusters

- Transferencia bidireccional.
- A y B independientes.
- Backpressure.
- Integridad de metadatos.
- Congestión.
- Arbitraje.

Prueba 10 — Integración progresiva

Ampliar la cantidad de clusters solamente después de aprobar las pruebas anteriores.

14. Criterios de aceptación

La interfaz no se considerará aprobada para integración RTL hasta cumplir:

- [ ] Contratos A y B implementados.
- [ ] Independencia de canales verificada.
- [ ] Emparejamiento por transaction ID y sequence ID verificado.
- [ ] Direccionamiento de cluster verificado.
- [ ] Direccionamiento global de tiles verificado.
- [ ] Ventanas de hasta 1.024 resultados verificadas.
- [ ] Errores de lectura verificados.
- [ ] Ciclo de vida de identificadores verificado.
- [ ] "COMPUTE_DONE" verificado.
- [ ] "RESULTS_DRAINED" verificado.
- [ ] "TRANSACTION_RELEASED" verificado.
- [ ] Separación de los tres hitos demostrada.
- [ ] Backpressure verificado.
- [ ] Buffers dimensionados.
- [ ] Reset y recuperación definidos.
- [ ] Routing y arbitraje verificados.
- [ ] Comunicación entre dos clusters verificada.
- [ ] Regresión funcional 32×32 conservada.

15. Decisiones pendientes antes del RTL

Todavía requieren análisis y cierre:

1. Profundidad de buffers A y B.
2. Profundidad de colas de emparejamiento.
3. Política de arbitraje.
4. Implementación y demostración de prevención de deadlock.
5. Cantidad de transacciones simultáneas.
6. Cantidad de ventanas simultáneas.
7. Capacidad y organización del almacenamiento de resultados.
8. Política de lectura parcial, descarte y cancelación.
9. Handshake de inicio y aceptación de transacciones.
10. Semántica completa de respuestas de error.
11. Política de secuencias iniciales, incrementos y detección de faltantes.
12. Distribución física del reloj.
13. Arquitectura definitiva de routing.
14. Dimensionamiento de recursos para la integración jerárquica.

No se fijarán valores arbitrarios para estos parámetros.

16. Secuencia de implementación

Una vez revisada y aprobada esta especificación:

1. Cerrar las decisiones pendientes que afectan el contrato.
2. Crear el RTL de interfaz de cluster.
3. Crear testbench independiente.
4. Verificar canales A y B.
5. Verificar emparejamiento.
6. Verificar direccionamiento.
7. Verificar lectura de resultados.
8. Verificar los tres hitos del ciclo de vida.
9. Verificar control y recuperación.
10. Implementar y verificar routing entre dos clusters.
11. Ejecutar regresión del cluster 32×32.
12. Integrar grupos progresivos.
13. Avanzar hacia la arquitectura global 1024×1024.

---

AINeuronX N200
Especificación de interfaz entre clusters
Versión 0.3 — Propuesta técnica revisada

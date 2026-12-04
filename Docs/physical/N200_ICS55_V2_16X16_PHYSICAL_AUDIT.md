AINeuronX N200 — ICS55 v2

Auditoría y plan de evaluación física 16×16

Estado: Documento de planificación técnica
Proyecto: AINeuronX N200
Objetivo: Evaluación física de una matriz sistólica 16×16
PDK objetivo: ICS55 v2
Frecuencia objetivo inicial: 75 MHz
Periodo de reloj: 13.333 ns
Biblioteca objetivo: "ICsprout55_SC9T_BASIC_SVT"

---

1. Objetivo

Este documento establece la base técnica para preparar una evaluación física independiente del AINeuronX N200 con una matriz sistólica de 16×16 bajo el PDK ICS55 v2.

La evaluación busca determinar la viabilidad de síntesis e implementación física de la arquitectura actual, obtener métricas reproducibles y documentar sus limitaciones.

Este trabajo no constituye una afirmación de fabricación, validación de silicio ni sign-off de foundry.

2. Arquitectura RTL objetivo

La evaluación debe utilizar la arquitectura sistólica actual y no diseños anteriores basados en topologías diferentes.

Módulos principales:

- "src/AINeuronX_N200_CORE.SV"
- "src/tiles/AINeuronX_TILE_XY.sv"
- "src/array/AINeuronX_N200_SYSTOLIC_NXN.sv"

Top de evaluación:

"AINeuronX_N200_SYSTOLIC_NXN"

Parámetros objetivo:

Parámetro| Valor
ARRAY_SIZE| 16
DATA_WIDTH| 16
VECTOR_LANES| 4
Número de tiles| 256
Resultado local por tile| 64 bits
Frecuencia objetivo| 75 MHz
Periodo de reloj| 13.333 ns

La configuración definitiva de síntesis deberá confirmar los nombres y valores de los parámetros directamente en el RTL antes de ejecutar el flujo.

3. Operación funcional

Cada canal de entrada transporta un vector de 64 bits compuesto por cuatro lanes de 16 bits.

La operación aritmética aprobada para el Core es una suma vectorial lane-wise:

- Cuatro operaciones de suma de 16 bits.
- Overflow modular de 16 bits.
- Sin saturación.
- Sin acumuladores MAC aprobados.
- Sin multiplicación matricial acumulativa aprobada.

Los streams A y B tienen propagación independiente:

- A: oeste hacia este.
- B: norte hacia sur.

Cada tile sincroniza las entradas A y B para su operación local, produce un resultado de 64 bits y conserva el resultado hasta completar el handshake correspondiente.

La evaluación física debe respetar esta semántica. No se debe describir ni configurar el diseño como un acelerador MAC si el RTL no implementa esa funcionalidad.

4. Validación funcional disponible

La matriz 16×16 cuenta con un testbench publicado:

"verification/ics55/tb_n200_systolic_16x16_ics55.sv"

SHA auditado:

"a148a3e312cbe7d126b98de104f5cca64bfa04be"

El workflow de simulación ICS55 reportó éxito e incluyó:

- Pruebas del Core.
- Pruebas de Tile.
- Pruebas de matrices 2×2, 4×4 y 8×8.
- Ocho transacciones de la matriz 16×16.
- Verificación de los 256 resultados locales por transacción.
- Verificación de propagación de los streams A y B.
- Retención de resultados bajo contrapresión.
- Recuperación de canales y buffers.

Resultado reportado:

"ALL 16X16 TESTS PASSED: 8"

Esta validación respalda los escenarios cubiertos por el testbench. No representa cobertura exhaustiva, síntesis, cierre temporal ni validación física.

5. PDK ICS55 v2

La evaluación tiene como objetivo el entorno ICS55 v2.

Características conocidas del entorno:

- Proceso objetivo de 55 nm.
- Biblioteca de celdas estándar de nueve tracks.
- Familia "ICsprout55_SC9T_BASIC_SVT".
- Variantes de biblioteca SVT, HVT y LVT.
- Alimentación de Core de 1.2 V.
- Alimentación de IO de 2.5 V.
- Tecnología 55LLULP, 1P6M.

Limitaciones conocidas:

- El PDK disponible es de carácter comunitario y de evaluación.
- No debe tratarse como un flujo completo de producción comercial.
- No se dispone de modelos SPICE en el entorno evaluado.
- No se dispone de extracción RC.
- No se ha confirmado una configuración Magic utilizable.
- Las comprobaciones DRC y LVS comunitarias no equivalen a sign-off de foundry.
- La disponibilidad de herramientas y reglas debe verificarse en el entorno concreto antes de ejecutar cada etapa.

La documentación final de resultados deberá identificar la versión exacta del PDK y de las herramientas que se utilicen.

6. Auditoría de la infraestructura existente

Se inspeccionaron configuraciones y scripts existentes en el repositorio.

Se encontraron configuraciones ICS55 anteriores que apuntan a diseños diferentes de la matriz sistólica actual.

Entre los problemas identificados:

1. "openlane_ics55/config.json" referencia un top anterior de 8×8 y módulos de una arquitectura NoC previa.
2. "openlane/config_ics55.json" también referencia módulos y topologías anteriores.
3. Algunas configuraciones utilizan archivos RTL que no corresponden al diseño sistólico actual.
4. El periodo de reloj de algunas configuraciones no coincide con el objetivo de 75 MHz.
5. El workflow ".github/workflows/build_ics55.yml" contiene un comando de clonación que no permite confirmar una instalación válida del PDK.
6. Existen restricciones SDC antiguas con periodos de reloj de 1 ns o 4 ns que no deben aplicarse a este experimento.
7. Los scripts Synopsys existentes apuntan a diseños y restricciones anteriores.
8. "src/top/AINeuronX_ICS55_CORE_TOP.sv" utiliza un top anterior y no representa un wrapper válido de la matriz sistólica 16×16 actual.

Por estas razones, ninguna de esas configuraciones debe considerarse validada para sintetizar el N200 16×16.

7. Separación de tecnologías

La infraestructura ICS55 debe mantenerse completamente separada de la infraestructura IHP SG13G2.

Los siguientes archivos pertenecen al flujo IHP y deben permanecer intactos:

- "src/top/AINeuronX_IHP_CHIP_TOP.sv"
- "openlane/config.json"
- "openlane/padring.cfg"
- ".github/workflows/gds_ihp_sg13g2.yml"

No se deben reutilizar para ICS55:

- Configuraciones de pads.
- Celdas filler.
- Archivos de padring.
- Restricciones tecnológicas.
- Scripts de implementación física.
- Modelos o referencias específicas de SG13G2.

El experimento ICS55 tendrá sus propios archivos y su propio workflow.

8. Métricas físicas requeridas

La evaluación deberá intentar obtener las siguientes métricas:

Métrica| Resultado esperado
Número de celdas| Medido después de síntesis
Área lógica| Medida después de síntesis
Área de Core| Medida si el flujo la produce
Utilización| Calculada a partir de áreas reportadas
Frecuencia objetivo| 75 MHz
Slack temporal| Medido por análisis temporal
Camino crítico| Identificado por STA
Fanout| Medido o reportado por herramienta
Consumo estimado| Solo si existen datos suficientes
Estado DRC| Reportar herramienta, reglas y alcance
Estado LVS| Reportar herramienta, reglas y alcance

Los resultados deben identificar claramente la etapa de la que proceden: síntesis, floorplan, placement, CTS, routing o análisis posterior.

No se deben mezclar estimaciones con mediciones.

9. Consumo y potencia

El consumo energético requiere especial cautela.

Debido a la ausencia de modelos SPICE y extracción RC confirmada, cualquier estimación de potencia deberá documentar:

- Herramienta utilizada.
- Biblioteca y modelos disponibles.
- Actividad de conmutación utilizada.
- Frecuencia y condiciones de operación.
- Supuestos aplicados.
- Limitaciones de precisión.

Si no existen datos suficientes, el informe deberá indicar que la potencia no pudo estimarse de forma confiable.

No se presentará una cifra de consumo como medición de silicio.

10. Alcance de la primera evaluación

La primera etapa se limitará a:

1. Confirmar el PDK y sus versiones.
2. Confirmar las herramientas disponibles.
3. Confirmar la biblioteca de celdas y su instalación.
4. Crear una configuración independiente para el N200 16×16.
5. Preparar restricciones de reloj coherentes con 75 MHz.
6. Confirmar que el flujo reconoce todos los módulos RTL requeridos.
7. Ejecutar síntesis y conservar los reportes.
8. Evaluar si es viable continuar hacia floorplan y etapas físicas posteriores.

No se asumirá que el flujo completo de generación de GDS está disponible hasta demostrarlo.

11. Organización propuesta

Los archivos nuevos del experimento deberán quedar separados de las configuraciones históricas.

Ruta documental:

"Docs/physical/N200_ICS55_V2_16X16_PHYSICAL_AUDIT.md"

La configuración, restricciones, scripts y workflow se definirán en una etapa posterior, después de verificar las herramientas y la instalación real del PDK.

No se deben sobrescribir archivos existentes para implementar esta evaluación.

12. Criterios para avanzar

La etapa de síntesis solo podrá comenzar cuando se cumplan estas condiciones:

- PDK ICS55 identificado y accesible.
- Biblioteca SVT localizada y reconocida.
- Herramientas y versiones identificadas.
- Top RTL actual confirmado.
- Lista de fuentes RTL completa y sin módulos antiguos.
- Restricciones temporales coherentes con 75 MHz.
- Configuración independiente revisada.
- Workflow de validación preparado.

Si alguna condición falla, se documentará el problema antes de continuar.

13. Conclusión

El AINeuronX N200 cuenta con una matriz sistólica 16×16 cuya funcionalidad ha sido validada mediante los escenarios de simulación publicados.

El siguiente desafío es demostrar que esa arquitectura puede sintetizarse y evaluarse físicamente bajo ICS55 v2 con una infraestructura correcta, reproducible y separada de los flujos tecnológicos anteriores.

La prioridad es obtener resultados verificables, no generar un GDS a cualquier costo.

AINeuronX N200 — Evaluación física ICS55 v2, 16×16.

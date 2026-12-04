AINeuronX N200 — Auditoría del entorno ICS55 v2

Proyecto: AINeuronX N200
Objetivo: Evaluación física de la matriz sistólica 16×16
PDK: ICsprout55 / ICS55 v2
Versión de referencia: "v2-2026.10.28"
Biblioteca objetivo: "ICsprout55_SC9T_BASIC_SVT"
Frecuencia objetivo: 75 MHz
Estado: Auditoría de entorno y planificación de validación

---

1. Propósito

Este documento establece los requisitos para preparar un entorno reproducible de síntesis y evaluación física del AINeuronX N200 16×16 con ICS55 v2.

La finalidad inmediata no es ejecutar síntesis ni generar GDS.

Primero se debe comprobar que el PDK, las bibliotecas, las herramientas y sus dependencias están disponibles y son compatibles.

El entorno se mantendrá separado de los flujos IHP SG13G2 existentes en el repositorio AINeuronX-NeuronOS.

2. Repositorio oficial del PDK

Repositorio:

"https://github.com/openecos-projects/icsprout55-pdk"

Versión fijada para esta evaluación:

"v2-2026.10.28"

No se utilizará una referencia móvil como "latest" en las ejecuciones reproducibles.

El README oficial describe el procedimiento general:

git clone https://github.com/openecos-projects/icsprout55-pdk
cd icsprout55-pdk
make unzip RELEASE_TAG=v2-2026.10.28

La descarga de los archivos grandes requiere "bzip2".

El Makefile de esa versión utiliza archivos de Release y verificaciones SHA-256 para comprobar su integridad.

La instalación deberá registrar:

- URL del repositorio.
- Tag utilizado.
- Commit exacto correspondiente al tag.
- Resultado de las verificaciones SHA-256.
- Fecha de instalación.
- Archivos y bibliotecas disponibles.

3. Bibliotecas objetivo

Biblioteca principal:

"ICsprout55_SC9T_BASIC_SVT"

Variantes disponibles en el paquete v2:

- SVT.
- HVT.
- LVT.

Para la primera evaluación del N200 se utilizará SVT.

No se mezclarán bibliotecas de diferentes familias de celdas en una misma implementación.

La evaluación deberá identificar y comprobar, como mínimo:

- Archivos Liberty.
- Archivos LEF.
- Modelos Verilog de celdas.
- Archivos GDS cuando la etapa física los requiera.
- Archivos tecnológicos correspondientes.

La disponibilidad de una biblioteca no implica que el flujo completo esté instalado o validado.

4. Estrategia de herramientas

Se consideran dos componentes distintos:

4.1 PDK oficial

Repositorio:

"openecos-projects/icsprout55-pdk"

Es la fuente de referencia para la versión oficial del PDK, sus archivos y sus bibliotecas.

4.2 Adaptación comunitaria para LibreLane

Repositorio:

"https://github.com/ckdur/icsprout55-openpdk"

Esta implementación comunitaria describe una adaptación de ICS55 para el ecosistema LibreLane.

Incluye documentación sobre:

- Organización de archivos del PDK.
- Instalación de bibliotecas.
- Configuración de LibreLane.
- Bibliotecas estándar de nueve tracks.
- Integración de comprobaciones físicas.
- Adaptación de archivos tecnológicos.

Esta adaptación no debe confundirse con el repositorio oficial del PDK.

Antes de adoptarla se deberán fijar y registrar:

- Commit exacto.
- Versión de LibreLane.
- Versión de OpenROAD y herramientas asociadas.
- Dependencias Python.
- Dependencias del sistema.
- Compatibilidad con la versión oficial ICS55 seleccionada.

No se utilizarán instrucciones de instalación de versiones distintas sin verificar su compatibilidad.

5. Diferencias entre los componentes oficiales y comunitarios

Es importante distinguir la disponibilidad de archivos en el PDK oficial de las funciones añadidas por herramientas comunitarias.

La documentación oficial del PDK identifica áreas pendientes de desarrollo, entre ellas modelos SPICE, extracción RC y otros componentes.

La adaptación comunitaria describe generación, conversión o integración de algunos de estos elementos en su propio entorno.

Por lo tanto:

- No se atribuirán automáticamente al PDK oficial archivos generados por terceros.
- No se asumirá que una adaptación comunitaria equivale a una herramienta de sign-off de foundry.
- No se afirmará que una comprobación está disponible hasta ejecutarla y revisar sus resultados.
- Se documentará el origen de cada archivo tecnológico y cada modelo utilizado.

6. Tamaño y estrategia de descarga

La descarga de bibliotecas puede representar un costo importante en tiempo y almacenamiento.

El Makefile oficial distribuye archivos Liberty y GDS mediante archivos de Release.

La estrategia deberá evitar descargar repetidamente los mismos archivos en cada ejecución.

Se evaluarán estas alternativas:

1. Descargar y verificar los archivos durante una etapa de preparación.
2. Conservar los archivos en un almacenamiento persistente autorizado.
3. Reutilizar los archivos instalados entre ejecuciones cuando la infraestructura lo permita.
4. Evitar subir bibliotecas completas al repositorio Git de AINeuronX.
5. No almacenar credenciales ni tokens dentro de archivos de configuración.

El tamaño total efectivo deberá medirse durante la descarga. No se utilizará una cifra aproximada como requisito definitivo sin comprobar los archivos y variantes seleccionados.

7. Configuración de entorno

La adaptación comunitaria documenta las siguientes variables para su instalación:

export PDK_ROOT=$(pwd)
export PDK=icsprout55

También documenta la integración de su plugin LibreLane mediante "PYTHONPATH".

Estas instrucciones son una referencia de esa adaptación. No se copiarán directamente a GitHub Actions hasta validar sus rutas, dependencias y versiones.

La configuración definitiva deberá identificar:

- Directorio raíz del PDK.
- Nombre del PDK.
- Biblioteca estándar seleccionada.
- Rutas de LEF y Liberty.
- Archivos tecnológicos.
- Plugin de LibreLane, si se utiliza.
- Herramientas instaladas y sus versiones.

8. Requisitos del diseño AINeuronX N200

Diseño objetivo:

"AINeuronX_N200_SYSTOLIC_NXN"

Fuentes RTL principales:

- "src/AINeuronX_N200_CORE.SV"
- "src/tiles/AINeuronX_TILE_XY.sv"
- "src/array/AINeuronX_N200_SYSTOLIC_NXN.sv"

Parámetros de evaluación:

Parámetro| Valor
ARRAY_SIZE| 16
DATA_WIDTH| 16
VECTOR_LANES| 4
Número de tiles| 256
Resultado local por tile| 64 bits
Frecuencia| 75 MHz
Periodo| 13.333 ns

Importante: el parámetro predeterminado "ARRAY_SIZE" del RTL es 8. La configuración de evaluación deberá establecer explícitamente el valor 16.

No se utilizarán tops antiguos de 8×8 ni la arquitectura NoC anterior.

9. Restricciones temporales

La primera evaluación utilizará:

- Reloj objetivo: 75 MHz.
- Periodo: 13.333 ns.

Las restricciones SDC definitivas deberán incluir los parámetros de reloj y las condiciones de entrada y salida que correspondan a las interfaces reales.

No se reutilizarán restricciones históricas de 1 ns, 4 ns ni configuraciones de 150 MHz.

Antes de ejecutar síntesis se comprobará que el archivo SDC se carga correctamente y que el reloj aparece en los reportes.

10. Entorno de ejecución

Se evaluará la posibilidad de utilizar un contenedor con herramientas EDA ya instaladas.

La documentación comunitaria identifica el contenedor:

"factory.symbioticeda.com/asic-all:dev"

No se considerará validado hasta comprobar:

- Que la imagen se puede descargar.
- Que la arquitectura del runner es compatible.
- Que las herramientas necesarias están presentes.
- Que LibreLane reconoce el PDK.
- Que la biblioteca SVT se puede localizar.
- Que la configuración de prueba puede cargarse.

La etiqueta "dev" no constituye por sí sola una garantía de reproducibilidad. Se deberá registrar el digest de imagen cuando esté disponible.

11. Plan de comprobación del entorno

La primera ejecución de GitHub Actions será exclusivamente de diagnóstico.

Debe comprobar, en este orden:

1. Disponibilidad del runner.
2. Disponibilidad de Docker o del entorno de ejecución elegido.
3. Descarga del contenedor.
4. Versiones de las herramientas.
5. Descarga o localización del PDK fijado.
6. Verificación de checksums.
7. Presencia de la biblioteca SVT.
8. Presencia de archivos LEF y Liberty.
9. Reconocimiento del PDK por LibreLane.
10. Reconocimiento de los archivos RTL del N200.
11. Reconocimiento de "ARRAY_SIZE=16".
12. Carga de las restricciones de reloj.

Esta ejecución no debe lanzar síntesis, placement, routing ni generación GDS.

El resultado esperado es un reporte de diagnóstico que permita decidir si el entorno está listo.

12. Reporte obligatorio

La ejecución deberá producir un resumen con:

Elemento| Resultado
Runner| Identificado
Sistema operativo| Identificado
Contenedor| Identificado
Digest de imagen| Registrado si existe
PDK| Versión y commit
Checksums| Resultado
Biblioteca SVT| Disponible / no disponible
LEF| Disponible / no disponible
Liberty| Disponible / no disponible
LibreLane| Versión
OpenROAD| Versión
RTL| Fuentes reconocidas
ARRAY_SIZE| 16 confirmado
SDC| Cargado / error
Síntesis| No ejecutada en esta etapa

Los fallos deberán detener la ejecución y quedar visibles en los logs.

13. Criterios de aprobación del entorno

El entorno se considerará preparado únicamente cuando:

- El PDK oficial esté fijado a una versión concreta.
- Los archivos descargados hayan superado las verificaciones disponibles.
- La biblioteca SVT esté reconocida.
- Las herramientas estén instaladas y sus versiones registradas.
- LibreLane reconozca la configuración ICS55.
- El RTL actual esté identificado correctamente.
- "ARRAY_SIZE=16" esté confirmado.
- Las restricciones de 75 MHz se carguen sin errores.
- El workflow termine correctamente y genere su reporte.

Un workflow exitoso de diagnóstico no significa que la síntesis o el flujo físico estén validados.

14. Límites de validación

ICS55 se presenta como una versión preview del PDK y su documentación advierte que no está certificada para producción comercial masiva.

Las comprobaciones de herramientas comunitarias deberán identificarse como tales.

No se afirmará:

- Sign-off de foundry.
- Calificación de fiabilidad.
- Validación de producción.
- Consumo real de silicio.
- Cierre físico completo.
- Fabricabilidad comercial.

Esas afirmaciones requieren evidencia adicional y, cuando corresponda, validación de la foundry.

15. Separación del flujo IHP

Este experimento no modificará:

- "openlane/config.json"
- "openlane/padring.cfg"
- ".github/workflows/gds_ihp_sg13g2.yml"
- "src/top/AINeuronX_IHP_CHIP_TOP.sv"

Los archivos nuevos de ICS55 deberán tener rutas independientes.

16. Próxima etapa

Una vez publicado y auditado este documento, se preparará un workflow independiente de GitHub Actions destinado exclusivamente a verificar el entorno ICS55.

Ese workflow deberá:

- Fijar versiones.
- Comprobar dependencias.
- Verificar el PDK.
- Comprobar bibliotecas.
- Confirmar el RTL 16×16.
- Generar un reporte de diagnóstico.

No ejecutará síntesis todavía.

Solo después de que el diagnóstico sea satisfactorio se preparará la configuración de síntesis física.

---

AINeuronX N200 — ICS55 v2

Objetivo inmediato: entorno reproducible, verificable y separado antes de la primera síntesis 16×16.

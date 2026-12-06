# Laboratorio 7 · Respuestas · E063

<!--
CÓMO SE RELLENA
- Copia este archivo como docs/bitacora/lab7-respuestas.md y pon tu código en el título.
- Responde con TUS números: cada respuesta cita el archivo de evidencia de donde sale (docs/bitacora/lab7/evidencia/...).
  Una cifra sin evidencia no puntúa. Las cifras del PPTX son de referencia: las tuyas serán parecidas, no iguales.
- 3 a 6 líneas por pregunta. No pegues salidas enteras: el archivo de evidencia ya las tiene.
- No borres los títulos: scripts/lab7/09-verificacion-final.sh comprueba que están todos.
-->

# Lab 7 · Respuestas

> **Nota:** las cifras salen de los ficheros de evidencia de `docs/bitacora/lab7/evidencia/`, que cito en cada respuesta. C01 está pendiente de repetir con mis propias cifras.

## Parte B · C01 · Más sesiones no es más rendimiento

1. ¿Cuántas llamadas por segundo y qué p95 tuviste con 1, 2 y 8 sesiones? ¿Qué número de sesiones recomiendas y por qué?

Con 1, 2 y 8 sesiones tuve 11,0 / 21,2 / 21,1 llamadas/s, y p95 de 92,7 / ~97 / 860,9 ms. Recomiendo **2 sesiones**: casi duplico el rendimiento y la latencia apenas sube. Con 8 no gano nada y el p95 se dispara; creo que es porque solo hay 2 CPU.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T173508Z_C01_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T173701Z_C01_observar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T173647Z_C01_validar.txt`.

2. ¿Qué evento domina con 8 sesiones y qué significa en Oracle Free?

Domina `resmgr:cpu quantum` (74,7 %). Significa que las sesiones esperan turno para usar CPU: solo un 25 % del tiempo están ejecutando.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T173509Z_C01_diagnosticar.txt`.

3. Comprueba la ley de Little (N = X · R) con tus tres medidas.

11,0 × 0,0903 ≈ 1,0; 21,2 × 0,0936 ≈ 2,0; 21,1 × 0,3743 ≈ 7,9. Cuadra en los tres casos.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T173701Z_C01_observar.txt`.

## Parte C · C03 · Literales y análisis completos

1. Análisis completos y tiempo con literales, con variables de enlace y con `CURSOR_SHARING = FORCE` (tus cifras).

Literales: 5.033 análisis completos, 900 ms. Binds: 28, 70 ms. FORCE: 28, 110 ms.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174322Z_C03_solucionar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T174442Z_C03_observar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T174432Z_C03_validar.txt`.

2. ¿Por qué FORCE es un puente y no la solución? ¿Qué ve el DBA en V$SQL que lo delata (FORCE_MATCHING_SIGNATURE)?

FORCE es un parche, no la solución, porque la aplicación sigue mandando literales y es Oracle quien los cambia por variables del sistema, en el ámbito donde se ponga (sesión, servicio o PDB; en mi práctica lo puse en la sesión). Además cambia también los literales que le daban información al optimizador. Se nota en V$SQL de dos formas. Sin FORCE, 5.000 `SQL_ID` distintos con 1 ejecución cada uno compartían la misma `FORCE_MATCHING_SIGNATURE` (14573098645096361820). Con FORCE sale un solo `SQL_ID` (`bba34k3qhx6j7`) con 5.000 ejecuciones y un texto con `:"SYS_B_0"` que no escribió nadie. Los análisis completos bajaron de 5.033 a 28, pero el tiempo (110 ms) sigue por encima de los binds (70 ms). La cura es poner binds en la aplicación y retirar FORCE.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174250Z_C03_diagnosticar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T174442Z_C03_observar.txt`.

## Parte C · C04 · El informe que se desborda a TEMP

1. Bloques de TEMP, tipo de pasada y tiempo del informe antes y después. ¿Qué hacía el disparador de logon?

Antes: 5.456 bloques en TEMP, 700 ms, 1 pasada. Después: 0 en TEMP, 370 ms. El disparador de logon fijaba `sort_area_size` a 1 MB y la política a MANUAL.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174503Z_C04_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T174510Z_C04_diagnosticar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T174545Z_C04_observar.txt`.

2. ¿Por qué el TOP 100 cabe en memoria y el informe completo no?

El TOP 100 solo tiene que quedarse con 100 filas (`SORT ORDER BY STOPKEY`), así que necesita KB: salió `OPTIMAL` con 0,0 MB de área y 50 ms. El informe completo ordena 1.000.000 de filas y necesita unos 48 MB en memoria óptima. El disparador `C04_LEGADO` dejaba la sesión en política MANUAL con `sort_area_size` de 1 MB (usó 1.016 KB), así que lo hizo en 1 pasada con 43 MB en TEMP. Al quitar el disparador pasó a AUTO, el área subió a 63,7 MB, salió `OPTIMAL`, 0 bloques en TEMP y 370 ms.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174510Z_C04_diagnosticar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T174545Z_C04_observar.txt`.

## Parte D · C07 · EXPLAIN PLAN frente al plan real

1. Copia el predicado que delata el problema en el plan real y explica de dónde sale.

`filter(TO_NUMBER("CODIGO_POSTAL")=:B1)` con `TABLE ACCESS FULL` sobre `PEDIDO` (plan 2571571058, coste 1448). Sale de que la web pasa el código postal como `NUMBER` (bind visto: 30038, NUMBER) y la columna es `VARCHAR2`. Oracle no convierte la variable, convierte la columna en cada fila, y por eso no puede usar `IX_T6_PED_CP`. El propio informe lo avisa: los predicados «preclude their use as keys in index range scan».

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174624Z_C07_diagnosticar.txt`.

2. Lecturas y p95 de V1 y V2. ¿Por qué EXPLAIN PLAN no lo vio?

V1: 5.227 lecturas por búsqueda y p95 31,6 ms. V2: 95 lecturas y p95 1,1 ms, con `INDEX RANGE SCAN`. EXPLAIN PLAN no lo vio porque no ejecuta nada ni mira el tipo de la variable: la trata como texto y me predijo un plan con índice (hash 2982358210, el mismo que luego tuvo V2) cuando el real de V1 era un recorrido completo. Solo `DISPLAY_CURSOR` enseñó el `TO_NUMBER`.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174616Z_C07_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T174624Z_C07_diagnosticar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T174748Z_C07_validar.txt`.

## Parte D · C08 · E-Rows frente a A-Rows

1. Estimación y filas reales antes y después del grupo de columnas. ¿En qué línea del plan se separan por primera vez?

Estimó 3 filas y llegaron 56. Se separan en la Id 3 (acceso a `CLIENTE`). Con las estadísticas del grupo estima 50.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174821Z_C08_diagnosticar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175130Z_C08_validar.txt`.

2. ¿Por qué el optimizador multiplicaba mal las dos selectividades?

Multiplicó como si `CIUDAD` y `COMUNIDAD` fueran independientes, pero una ciudad está en una sola comunidad. Por eso se quedó unas 19 veces por debajo.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174821Z_C08_diagnosticar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175130Z_C08_validar.txt`.

## Parte E · C12 · Estadísticas obsoletas

1. Filas según las estadísticas y reales; método de unión y lecturas antes y después.

Estimó 100 filas y había 200.100. `NESTED LOOPS` con 212.169 lecturas pasó a `HASH JOIN` con 5.907.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175241Z_C12_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175249Z_C12_diagnosticar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175359Z_C12_validar.txt`.

2. ¿Por qué la tarea automática no lo habría arreglado a tiempo? ¿Quién debe recoger y cuándo?

La tarea automática solo corre en su ventana, y la siguiente es mañana a las 22:00. Creo que debe recoger el DBA o el proceso de carga, justo después de cargar.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175405Z_C12_observar.txt`.

## Parte E · C13 · El ciclo de estadísticas con red

1. Describe el ciclo que seguiste (pendientes, probar, publicar, restaurar, bloquear) con la vista que comprueba cada paso.

**Antes:** sin histograma el optimizador estimaba 250.000 filas y eran 185.277 reales; `STALE = YES` en `DBA_TAB_STATISTICS`.

1. **Pendientes:** `SET_TABLE_PREFS('T6','PEDIDO','PUBLISH','FALSE')` y `GATHER_TABLE_STATS` con histograma en `ESTADO`. Lo miré con `DBA_TAB_STATISTICS` (publicadas, 17:54:21) y `DBA_TAB_PENDING_STATS` (pendientes, 17:55:02).
2. **Probar:** `optimizer_use_pending_statistics = TRUE` solo en mi sesión. Con ellas estimó 185.277 filas (reales 185.277).
3. **Publicar:** `PUBLISH_PENDING_STATS` y `PUBLISH` otra vez a TRUE. `DBA_TAB_STATISTICS` pasó a `STALE = NO`.
4. **Restaurar:** `RESTORE_TABLE_STATS` a hace 60 s. Vi las versiones en `DBA_TAB_STATS_HISTORY` (retención 31 días) y en `DBA_TAB_COL_STATISTICS` el histograma de `ESTADO` volvió a `NONE`. Lo hice solo como prueba.
5. **Bloquear:** `LOCK_TABLE_STATS`, y `DBA_TAB_STATISTICS.STATTYPE_LOCKED` salió `ALL`.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175427Z_C13_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175504Z_C13_solucionar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T175531Z_C13_observar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T175522Z_C13_validar.txt`.

2. ¿Qué error obtuviste al recoger sobre estadísticas bloqueadas y cómo se recoge si de verdad hace falta?

Salió `ORA-20005: object statistics are locked (stattype = ALL)` porque las estadísticas estaban bloqueadas. Si de verdad hace falta, se recogen con `force => TRUE` (o con `UNLOCK_TABLE_STATS`, que fue lo que hice).

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175531Z_C13_observar.txt`.

## Parte E · C14 · El índice invisible

1. Lecturas por apertura del panel antes y después. ¿Cómo probaste el índice sin que lo viera nadie más?

Antes 5.266 lecturas y 9,6 ms por apertura; después 118 lecturas y 0,17 ms. Creé `IX_T6_C14_PEND (estado, canal, fecha_pedido)` como `INVISIBLE`: en ese estado el plan seguía siendo `TABLE ACCESS FULL`, así que ninguna otra sesión lo notó. En mi sesión puse `optimizer_use_invisible_indexes = TRUE` y salió `INDEX RANGE SCAN` con 116 buffers. Con la prueba buena, `ALTER INDEX ... VISIBLE`.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175603Z_C14_solucionar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T175646Z_C14_validar.txt`.

2. Redo con el índice INVISIBLE y VISIBLE: ¿qué demuestra?

Con o sin visibilidad el redo sube igual (10.403 KB frente a 9.007 KB sin índice): un índice invisible sigue mantenido en cada cambio.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T175653Z_C14_observar.txt`.

## Parte F · C17 · INC-604 con AWR, ASH y ADDM

1. SLI y SLO; p95 antes y después; instantáneas AWR que usaste.

SLI 20,5 llamadas/s y p95 36,5 ms, con SLO < 20 ms: incumple. Después, p95 0,98 ms. Snapshots AWR 287 → 288.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T180133Z_C17_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180508Z_C17_validar.txt`.

2. ¿Qué dijeron ASH, AWR y ADDM, y qué no podían decirte? ¿Cuál fue el ÚNICO cambio?

ASH: 256 muestras `ON CPU` en `0dbx7196jdajy` (más 5 en `resmgr:cpu quantum`). AWR (287 → 288): ese mismo SQL con 7.240 ejecuciones, 239,2 s y 5.054 lecturas por ejecución. ADDM: 270 s de tiempo de base de datos, 2,23 sesiones activas de media y «no findings». Ninguno me dijo por qué lee tanto: eso lo vi en el plan real, con `filter(TO_NUMBER("CODIGO_POSTAL")=:B1)`. El único cambio fue pasar de `APP.BUSCAR_CP_V1` (`P_CP NUMBER`) a `APP.BUSCAR_CP_V2` (`P_CP VARCHAR2`), llamándola con `TO_CHAR(:cp)`. Con la misma carga: 94 lecturas por ejecución frente a 5.054, y 28.128 búsquedas frente a 7.385.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T180215Z_C17_diagnosticar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T180508Z_C17_validar.txt`.

## Parte F · C18 · SQL Plan Management

1. PLAN_HASH_VALUE y lecturas del lunes, del martes y con la línea base.

Lunes: plan 1767728868, 194 lecturas. Martes: plan 2571571058, 5.227 lecturas. Con la línea base: plan 1767728868, 192 lecturas, 3,1 ms.

2. ¿Qué hizo la evolución con el plan nuevo y por qué? ¿Qué queda pendiente para que no vuelva a pasar?

El plan nuevo no se aceptó porque salió peor que la base. La recogida nocturna borró el histograma de `ESTADO`. Pendiente: conservar ese histograma y revisar SPM periódicamente.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T180533Z_C18_provocar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180552Z_C18_entender.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180608Z_C18_diagnosticar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180633Z_C18_solucionar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180739Z_C18_validar.txt`, `docs/bitacora/lab7/evidencia/casos/20261206T180747Z_C18_observar.txt`.
## Parte G · Incidente 1 · INC-605

- **Síntoma:** el informe de cestas abandonadas, que tardaba alrededor de 1 s según el ticket, iba mucho peor. No tengo el tiempo en segundos medido, así que lo documento con lo que sí tengo: `CESTA` tenía estadísticas de 100 filas frente a 213.100 reales, tras una carga de 213.000 filas nuevas, y el informe usaba bucles anidados.
- **Playbook:** PB-3 (el plan cambió) y RB-2 (estadísticas con red). Con `t6 estad CESTA` vi las estadísticas y el bloqueo, y con `t6 plan` el método de unión.
- **Causa:** `CESTA` se analizó cuando tenía 100 filas y sus estadísticas quedaron bloqueadas (`ALL`). Entraron 213.000 filas nuevas, el optimizador seguía creyendo que eran 100 y eligió bucles anidados. La tarea automática se salta las tablas bloqueadas, así que nunca lo corrigió.
- **Arreglo:** `UNLOCK_TABLE_STATS` y después `GATHER_TABLE_STATS` sobre `CESTA`. Resultado: 213.100 filas en estadísticas frente a 213.100 reales, el informe pasa a `HASH JOIN` y el bloqueo queda en `NO`.
- **Verificación:** `docs/bitacora/lab7/evidencia/incidentes/20261206T181235Z_INC-605_verificar.txt` (3 OK). El fallo de antes está en `docs/bitacora/lab7/evidencia/incidentes/20261206T180955Z_INC-605_verificar.txt`.
- **Prevención:** no bloquear estadísticas de una tabla cuyo volumen cambia, o recoger de forma explícita justo después de cada carga.

## Parte G · Incidente 2 · INC-607

- **Síntoma:** el historial de pedidos del cliente 7111 leía 8.929 bloques (18:14) y 9.614 (18:16), con el recorrido completo en 5.000. Las tres comprobaciones salían en FALLO.
- **Playbook:** PB-3 y RB-4 (SPM). Usé `t6 plan`, `t6 spm lista` y `DBA_SQL_PLAN_BASELINES`.
- **Causa:** una línea base `FIXED` obligaba al recorrido completo de `PEDIDO`. El índice por `ID_CLIENTE` existía, pero el optimizador no podía usarlo mientras hubiera un plan fijado.
- **Arreglo:** `DBMS_SPM.DROP_SQL_PLAN_BASELINE` con el handle de la línea base y vaciar la shared pool. Mi primer intento falló con `ORA-38131` porque dejé el texto `HANDLE` sin sustituir. Después de borrarla el historial ya usaba el índice, pero seguía en 3.120 y 3.156 lecturas porque INC-610 estaba activo a la vez. Al resolver INC-610 bajó a 50.
- **Verificación:** `docs/bitacora/lab7/evidencia/incidentes/20261206T182344Z_INC-607_verificar.txt` (4 OK). Los intentos anteriores están en las verificaciones de las 18:14 a las 18:20, y el error de SPM en `docs/bitacora/lab7/evidencia/herramientas/20261206T181443Z_t6-spm.txt`.
- **Prevención:** no fijar planes sin medirlos; dejar que SPM los evolucione solo con planes mejores y revisar las líneas base de vez en cuando.

## Parte G · Incidente 3 · INC-610

- **Síntoma:** varias pantallas de la web iban lentas a la vez desde la mañana. En `FREEPDB1`, `optimizer_index_cost_adj` valía 5100 (lo normal es 100).
- **Playbook:** PB-3 paso 3: buscar parámetros con `ISDEFAULT = FALSE` en `V$SYSTEM_PARAMETER`.
- **Causa:** un «ajuste» hecho a nivel de PDB encarecía los índices para todas las consultas. Por eso fallaban varias pantallas a la vez: la causa era común y no una sola sentencia.
- **Arreglo:** `ALTER SYSTEM RESET optimizer_index_cost_adj SCOPE = BOTH` y vaciar la shared pool. Uso `RESET` y no `SET = 100` porque así el valor desaparece también del SPFILE de la PDB. Resultado: 100 por defecto y la V2 de la búsqueda vuelve a `IX_T6_PED_CP`.
- **Verificación:** `docs/bitacora/lab7/evidencia/incidentes/20261206T182341Z_INC-610_verificar.txt` (4 OK).
- **Prevención:** cambiar parámetros solo con gestión de cambios y registro, y mirar `ISDEFAULT = FALSE` cuando cambian muchos planes a la vez.

## Parte H · Reflexión

1. De todo el laboratorio, ¿qué cambio dio más mejora por menos riesgo? Justifícalo con tus números.

El cambio de C07 y C17: llamar a la búsqueda por código postal con el tipo correcto (`TO_CHAR` en vez de `NUMBER`). Bajó de 5.227 a 95 lecturas por búsqueda (C07) y el p95 de 36,5 ms a 0,98 ms, con 28.128 búsquedas frente a 7.385 en la misma carga (C17). No hubo que tocar la base de datos: ni índices, ni parámetros, ni estadísticas. Si sale mal, se vuelve a llamar a `BUSCAR_CP_V1`. En cambio, el índice de C14 también mejoró mucho (5.266 a 118 lecturas), pero cuesta más redo al escribir (9.007 KB a 10.403 KB al cambiar 20.000 pedidos) y es un cambio de esquema. Y `CURSOR_SHARING = FORCE` en C03 redujo los análisis de 5.033 a 28, pero cambia todos los literales del ámbito donde se pone (sesión, servicio o PDB) y tapa el defecto de la aplicación. Lo que me llevo es que antes de añadir un índice o tocar un parámetro hay que mirar el plan real, porque aquí la causa era un tipo de dato.

Evidencia: `docs/bitacora/lab7/evidencia/casos/20261206T174748Z_C07_validar.txt` y `docs/bitacora/lab7/evidencia/casos/20261206T180508Z_C17_validar.txt`.

2. Un caso no evaluable (sin ★) que hayas hecho y qué aprendiste de él (opcional, cuenta para la certificación).

No hice ningún caso sin ★; en el laboratorio solo hice los diez con ★ (C01, C03, C04, C07, C08, C12, C13, C14, C17 y C18) y los tres incidentes.

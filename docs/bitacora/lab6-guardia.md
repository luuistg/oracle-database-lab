# Lab 6 · Guardia nocturna · Postmortems (E063)

## INC-601 · Pantalla de secretaría colgada al guardar la ficha del alumno 101
- Detección: 13:14 UTC · ticket de Secretaría (Ana García): la pantalla se queda colgada al guardar.
- Impacto: ANA_GARCIA no pudo guardar ninguna ficha mientras duró el bloqueo (unos 30 s en el laboratorio; en la vida real, hasta que alguien lo viera).
- Diagnóstico: `08-diagnostico.sql`, sección 1: la sesión 24 (ANA_GARCIA, secretaria/ficha-alumno) esperaba `enq: TX - row lock contention` con BLOQ=22. La 22 era APP_ACADEMIA (matriculas/cierre-periodo), en `PL/SQL lock timer` (inactiva, con la transacción abierta). Sección 2: fila 5 del bloque 781 de ACA_ESTUDIANTES. Sección 4: la transacción de la 22 solo tenía USED_UBLK=1 y USED_UREC=1, así que deshacerla costaba casi nada.
- Causa raíz: un proceso de cierre de periodo de la aplicación modificó una fila y no hizo COMMIT ni ROLLBACK, y dejó la transacción abierta y la fila bloqueada. El evento enq: TX no es un fallo de la base, es una sesión esperando a otra.
- Intervención: `ALTER SYSTEM KILL SESSION '22,54012' IMMEDIATE;` en FREEPDB1 (`scripts/lab6/08-intervencion-inc1.sql`). Es lo mínimo: una sesión, no la instancia, y con casi nada que deshacer.
- Validación: segunda ejecución de `08-diagnostico.sql`: secciones 1 a 4 vacías (nadie espera) y el alumno 101 en ACTIVO.
- Acción preventiva: alerta con `08-diagnostico.sql` cuando haya sesiones con `blocking_session` más de 60 s; que la aplicación confirme o deshaga siempre al final de cada lote; y revisar con el equipo de la aplicación un tiempo máximo para las transacciones inactivas.

## INC-602 · La aplicación no conecta: ORA-12514
- Detección: 13:15 UTC · ticket del equipo de matrículas.
- Impacto: ninguna instancia de la aplicación pudo conectar por academia_app mientras duró el fallo.
- Diagnóstico: `turno.sql` (preguntas 2 y 3): instancia OPEN/ALLOWED y FREEPDB1 READ WRITE, así que la base no estaba caída. `08-diagnostico.sql`, sección 6: academia_app con ARRANCADO=NO y FREEPDB1 SI. `lsnrctl status` no listaba academia_app (sí freepdb1). `app.sh` daba ORA-12514 por academia_app.
- Causa raíz: el servicio existía pero estaba parado, y el listener solo anuncia servicios arrancados. ORA-12514 viene del listener, no de la base. Que no sobreviviera a un reinicio no estaba cubierto por ningún control.
- Intervención: `EXEC DBMS_SERVICE.START_SERVICE('academia_app')` y `ALTER PLUGGABLE DATABASE freepdb1 SAVE STATE;` en FREEPDB1 (`scripts/lab6/08-intervencion-inc2.sql`). El SAVE STATE hace que vuelva a arrancar tras un reinicio.
- Validación: `08-diagnostico.sql` sección 6 con academia_app en SI y `app.sh scripts/lab6/06-app-sigue.sql` entrando por academia_app (ROL_APP_ACADEMIA, 17 600 estudiantes).
- Acción preventiva: añadir la sección 6 de `08-diagnostico.sql` (servicios existentes frente a arrancados) a `turno.sql`, y validar cada arranque por el camino del consumidor con `app.sh`, no solo con C##OPS_RO.

## INC-603 · La aplicación no entra: ORA-28000
- Detección: 13:15 UTC · ticket del equipo de matrículas tras el despliegue de las 21:00.
- Impacto: la aplicación no pudo abrir ninguna sesión con APP_ACADEMIA mientras la cuenta estuvo bloqueada.
- Diagnóstico: `08-diagnostico.sql`, sección 7: APP_ACADEMIA en `LOCKED` (no `LOCKED(TIMED)`), perfil DEFAULT con FAILED_LOGIN_ATTEMPTS = 10 y sin intentos fallidos registrados. Un bloqueo por intentos habría salido como LOCKED(TIMED); este lo hizo una persona o un script. La nota del ticket apunta al script trimestral de bajas.
- Causa raíz: el script de bajas bloquea cuentas por criterio de «no es una persona activa» y no distingue entre cuentas de personas y cuentas de aplicación. La cuenta estaba bloqueada, pero eso es el síntoma.
- Intervención: `ALTER USER app_academia ACCOUNT UNLOCK;` en FREEPDB1 (`scripts/lab6/08-intervencion-inc3.sql`): solo esa cuenta, sin tocar contraseña ni esquema.
- Validación: `08-diagnostico.sql` sección 7 vacía y `app.sh` entrando por academia_app sin ORA-28000.
- Acción preventiva: excluir del script de bajas las cuentas de aplicación (lista explícita o un perfil/rol propio) y alertar cuando una cuenta de aplicación pase a LOCKED. Al terminar usé `08-guardia.sh limpiar` solo para dejar el entorno como estaba antes de la guardia; no era necesario para resolver ninguno de los tres incidentes.

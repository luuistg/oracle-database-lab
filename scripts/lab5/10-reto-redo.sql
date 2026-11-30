-- scripts/lab5/10-reto-redo.sql — tercer cambio de log (mi base tiene 3 grupos) y reto de la Parte K: dimensionar el redo
-- Uso: bash scripts/ops/sysdba.sh scripts/lab5/10-reto-redo.sql <evidencia>
SET LINESIZE 160 PAGESIZE 100 FEEDBACK OFF
COLUMN member FORMAT A44
PROMPT == Con 3 grupos hacen falta 3 cambios para escribir todos los miembros nuevos ==
ALTER SYSTEM SWITCH LOGFILE;
SELECT group#, member, status FROM v$logfile ORDER BY group#, member;
PROMPT == Reto K: cambios de log por hora (hoy) ==
SELECT TO_CHAR(first_time, 'YYYY-MM-DD HH24') AS hora, COUNT(*) AS cambios
  FROM v$log_history WHERE first_time > SYSDATE - 1 GROUP BY TO_CHAR(first_time, 'YYYY-MM-DD HH24') ORDER BY 1;
PROMPT == Redo generado (archivado) por hora hoy, en MB ==
SELECT TO_CHAR(first_time, 'YYYY-MM-DD HH24') AS hora, COUNT(*) AS archivados, ROUND(SUM(blocks * block_size) / 1048576) AS mb
  FROM v$archived_log WHERE first_time > SYSDATE - 1 AND dest_id = 1 GROUP BY TO_CHAR(first_time, 'YYYY-MM-DD HH24') ORDER BY 1;
EXIT

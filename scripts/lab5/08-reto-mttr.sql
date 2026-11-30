-- scripts/lab5/08-reto-mttr.sql — reto de la Parte I: cómo crecen el MTTR estimado y el redo pendiente con un UPDATE de 20 000 filas
-- Uso: bash scripts/ops/sysdba.sh scripts/lab5/08-reto-mttr.sql <evidencia>
SET LINESIZE 160 PAGESIZE 100 FEEDBACK OFF
PROMPT == Antes: checkpoint completo ==
ALTER SYSTEM CHECKPOINT;
SELECT estimated_mttr, actual_redo_blks FROM v$instance_recovery;
PROMPT == Paso 1 de 13-lgwr-dbwn.sql: UPDATE de las 20 000 filas y COMMIT, SIN checkpoint ==
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE admin_academia.aca_estudiantes SET estado = estado;
COMMIT;
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT estimated_mttr, actual_redo_blks FROM v$instance_recovery;
EXIT

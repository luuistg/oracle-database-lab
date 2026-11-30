-- scripts/lab5/15-reto-alerta.sql — reto de la Parte P: devuelve UNA fila solo si hay que despertar a alguien
-- Uso: bash scripts/ops/ro.sh scripts/lab5/15-reto-alerta.sql   (C##OPS_RO, solo lectura)
-- Alerta si la FRA pasa del 85 % o si no hay ninguna copia RMAN completada en las últimas 24 h.
SET SQLFORMAT DEFAULT
SET LINESIZE 150 PAGESIZE 50 FEEDBACK OFF
COLUMN alerta FORMAT A100
PROMPT == Alertas (sin filas = todo bien) ==
SELECT 'FRA al ' || ROUND(100 * space_used / space_limit, 1) || ' % (umbral 85 %)' AS alerta
  FROM v$recovery_file_dest WHERE space_limit > 0 AND space_used / space_limit > 0.85
UNION ALL
SELECT 'Ninguna copia RMAN completada en las últimas 24 h' FROM dual
 WHERE NOT EXISTS (SELECT 1 FROM v$rman_backup_job_details WHERE status = 'COMPLETED' AND end_time > SYSDATE - 1);

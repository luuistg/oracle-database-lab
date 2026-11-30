-- scripts/lab5/01-reto-bfr.sql — reto de la Parte B: filas por bloque reales (DBMS_ROWID) frente a NUM_ROWS / BLOCKS
-- Uso: bash scripts/ops/sysdba.sh scripts/lab5/01-reto-bfr.sql <evidencia>
ALTER SESSION SET CONTAINER = FREEPDB1;
SET LINESIZE 120 FEEDBACK OFF
PROMPT == Reto B: filas por bloque en PEDIDO (DBMS_ROWID) frente a NUM_ROWS / BLOCKS ==
SELECT MIN(n) AS min_filas, ROUND(AVG(n), 1) AS media, MAX(n) AS max_filas, COUNT(*) AS bloques_con_filas
  FROM (SELECT DBMS_ROWID.ROWID_BLOCK_NUMBER(ROWID) AS blk, COUNT(*) AS n FROM tiendasur.pedido GROUP BY DBMS_ROWID.ROWID_BLOCK_NUMBER(ROWID));
SELECT num_rows, blocks, ROUND(num_rows / blocks, 1) AS bfr_estadisticas FROM dba_tables WHERE owner = 'TIENDASUR' AND table_name = 'PEDIDO';
EXIT

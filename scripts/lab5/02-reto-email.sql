-- scripts/lab5/02-reto-email.sql — reto de la Parte C: altura de UX_CLI_EMAIL calculada y medida
-- Uso: bash scripts/ops/sysdba.sh scripts/lab5/02-reto-email.sql <evidencia>
SET LINESIZE 170 PAGESIZE 100 FEEDBACK OFF
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT == Cálculo a mano: 30 B por entrada -> 7996 / 30 = 266 por hoja (al 90 %: ~240) -> 100 000 / 240 = ~417 hojas -> 1 + ceil(log_543(417)) = 2 ==
ANALYZE INDEX tiendasur.ux_cli_email VALIDATE STRUCTURE;
SELECT name, height AS altura, lf_blks AS hojas, br_blks AS ramas, ROUND(lf_rows_len / lf_rows, 1) AS bytes_entrada_hoja,
       ROUND(br_rows_len / br_rows, 1) AS bytes_entrada_rama, FLOOR(br_blk_len / (br_rows_len / br_rows)) AS fo_max, pct_used
  FROM index_stats;
ANALYZE INDEX tiendasur.pk_cliente VALIDATE STRUCTURE;
SELECT name, height AS altura, lf_blks AS hojas, br_blks AS ramas, ROUND(lf_rows_len / lf_rows, 1) AS bytes_entrada_hoja, pct_used
  FROM index_stats;
EXIT

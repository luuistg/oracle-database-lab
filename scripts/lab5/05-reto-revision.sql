-- scripts/lab5/05-reto-revision.sql — reto de la Parte F: revisión de código de la consulta del panel de atención al cliente
-- Original: SUBSTR(telefono, 1, 3) = '600' OR UPPER(apellidos) = 'GIL'  (rompe la regla 1 dos veces y, por eso, también la 5)
-- Reescrita: telefono LIKE '600%' OR apellidos = 'Gil'  (los apellidos se guardan con mayúscula inicial: 'Pérez Castro')
-- Uso: bash scripts/ops/sysdba.sh scripts/lab5/05-reto-revision.sql <evidencia>
SET LINESIZE 220 PAGESIZE 100 FEEDBACK OFF
ALTER SESSION SET CONTAINER = FREEPDB1;
SET SERVEROUTPUT ON FORMAT WRAPPED
CREATE INDEX tiendasur.ix_cli_telefono ON tiendasur.cliente (telefono);
CREATE INDEX tiendasur.ix_cli_apellidos ON tiendasur.cliente (apellidos);
EXEC lab_tools.medir.consulta('revision original', q'[SELECT * FROM tiendasur.cliente WHERE SUBSTR(telefono, 1, 3) = '600' OR UPPER(apellidos) = 'GIL']')
EXEC lab_tools.medir.consulta('revision reescrita', q'[SELECT * FROM tiendasur.cliente WHERE telefono LIKE '600%' OR apellidos = 'Gil']')
DROP INDEX tiendasur.ix_cli_telefono;
DROP INDEX tiendasur.ix_cli_apellidos;
SELECT COUNT(*) AS indices_tiendasur FROM dba_indexes WHERE owner = 'TIENDASUR';
EXIT

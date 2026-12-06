-- INC-602: la base está abierta; el servicio academia_app existe pero está parado (ORA-12514 viene del listener).
-- Intervención mínima: arrancar ese servicio en FREEPDB1 y guardar el estado para que sobreviva a un reinicio.
ALTER SESSION SET CONTAINER = freepdb1;
EXEC DBMS_SERVICE.START_SERVICE('academia_app')
ALTER PLUGGABLE DATABASE freepdb1 SAVE STATE;

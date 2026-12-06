-- INC-601: intervención mínima. El bloqueador es la sesión 22,54012 (APP_ACADEMIA, módulo matriculas, 1 registro de undo).
-- Se mata solo esa sesión, no la instancia ni el servicio. Desde la raíz, dentro de la PDB afectada.
ALTER SESSION SET CONTAINER = freepdb1;
ALTER SYSTEM KILL SESSION '22,54012' IMMEDIATE;

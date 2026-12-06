-- INC-603: APP_ACADEMIA está LOCKED (no LOCKED(TIMED)): la bloqueó una persona o un script, no los intentos fallidos
-- (el perfil DEFAULT permite 10 y no hay fallos). Intervención mínima: desbloquear solo esa cuenta.
ALTER SESSION SET CONTAINER = freepdb1;
ALTER USER app_academia ACCOUNT UNLOCK;

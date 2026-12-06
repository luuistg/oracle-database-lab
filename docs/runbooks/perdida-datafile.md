# Runbook: se ha perdido un datafile (fallo de medio)

Para quien esté de guardia y no haya hecho el Lab 5. Basado en el simulacro D (`scripts/lab5/14d-perdida-datafile.sh`).

## 1. Síntoma

Las consultas sobre unas tablas fallan y en el alert log aparece algo así:

- `ORA-01116: error in opening database file N` → qué número de archivo falla
- `ORA-01110: data file N: '/ruta/archivo.dbf'` → qué archivo es (la ruta)
- `ORA-27041: unable to open file` + `Linux Error: 2: No such file or directory` → la causa en el sistema operativo (el archivo no está)
- A veces también `ORA-63999: data file suffered media failure` → Oracle ha cerrado la PDB entera para protegerla

## 2. Comprobaciones antes de tocar nada

```sql
-- ¿Estamos en ARCHIVELOG? Si no, solo se puede restaurar la base entera desde la última copia en frío
SELECT log_mode FROM v$database;
-- ¿En qué estado está la PDB? (READ WRITE o MOUNTED)
SELECT name, open_mode FROM v$pdbs;
```

```
RMAN> LIST BACKUP OF DATAFILE N;     -- ¿hay copia de ese archivo?
```

Si no hay copia de RMAN o la base está en NOARCHIVELOG: **avisar al responsable antes de seguir**, se pueden perder datos.

## 3. Reparación

Conectado con `docker exec -it oralab-26ai bash` y luego `sqlplus / as sysdba` y `rman target /`.

**Camino 1 — la PDB sigue abierta (READ WRITE):**

```sql
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER DATABASE DATAFILE N OFFLINE;
```
```
RMAN> RESTORE DATAFILE N;
RMAN> RECOVER DATAFILE N;
```
```sql
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER DATABASE DATAFILE N ONLINE;
```

**Camino 2 — Oracle cerró la PDB (MOUNTED, ORA-63999):**

1. Esperar a que `v$pdbs` diga `MOUNTED` del todo (si se está cerrando, RMAN falla con ORA-01089).
2. `RESTORE DATAFILE N;` y `RECOVER DATAFILE N;` en RMAN.
3. `ALTER DATABASE DATAFILE N ONLINE;` dentro de la PDB.
4. `ALTER PLUGGABLE DATABASE FREEPDB1 OPEN;`

Si el archivo perdido es de SYSTEM o del undo de la raíz: `SHUTDOWN ABORT`, `STARTUP MOUNT`, `RESTORE`, `RECOVER` y `ALTER DATABASE OPEN`.

## 4. Cómo comprobar que ha funcionado

```sql
SELECT name, open_mode FROM v$pdbs;          -- FREEPDB1 tiene que estar READ WRITE
SELECT COUNT(*) FROM admin_academia.aca_estudiantes;   -- la tabla vuelve a responder
```

Y mirar que un cambio hecho después de la copia sigue ahí (en el simulacro, la fila 104 en EGRESADO): eso significa que RECOVER aplicó el redo y no se ha perdido nada (RPO = 0).

Al reabrir la PDB pueden salir `ORA-01113`/`ORA-01110` de otros archivos en el alert log: es normal, son de la comprobación al abrir.

## 5. A quién avisar

- Al responsable de la base (en el curso, el profesor) en cuanto se detecta, con el número de archivo y la hora.
- Al terminar: hora del fallo, hora de vuelta al servicio (RTO) y si se perdió algo (RPO).
- Revisar después por qué se perdió el archivo (disco, permisos, alguien lo borró).

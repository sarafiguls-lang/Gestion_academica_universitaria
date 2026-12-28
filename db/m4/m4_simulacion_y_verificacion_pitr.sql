USE gestion_academica;
SHOW MASTER STATUS;
SELECT NOW() AS hora_previa_backup;
SELECT COUNT(*) AS total_calificaciones FROM CALIFICACION;
SELECT COUNT(*) AS total_activos FROM ACTIVO;
INSERT INTO ACTIVO (idalumno, id_titulacion, fechaalta, fecha_baja, estado)
VALUES (1, 1, CURDATE(), NULL, 'Activo');
SELECT NOW() AS hora_tras_insert_valido;
SHOW MASTER STATUS;

-- 3. Simular desastre (ejecutar solo cuando toque probar la recuperación)
-- DROP TABLE CALIFICACION;
-- 4. Comprobaciones DESPUÉS de restaurar el backup y aplicar el binary log hasta el punto previo al DROP TABLE:
-- USE gestion_academica;
-- SELECT COUNT(*) AS total_calificaciones_recuperadas FROM CALIFICACION;
-- SELECT * FROM ACTIVO WHERE idalumno = 1 ORDER BY idactivo DESC LIMIT 5;
USE gestion_academica;
CREATE OR REPLACE VIEW vista_estudiantes_enmascarado AS
SELECT 
    e.idalumno,
    e.nombre,
    e.apellido,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(e.email_cifrado, c.clave) AS CHAR), 2),
        '*****@',
        SUBSTRING_INDEX(CAST(AES_DECRYPT(e.email_cifrado, c.clave) AS CHAR), '@', -1)
    ) AS email_enmascarado,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(e.cumpleanos_cifrado, c.clave) AS CHAR), 4),
        '-**-**'
    ) AS cumpleanos_enmascarado,
    e.fechaalta
FROM ESTUDIANTE e
JOIN CLAVE_MAESTRA c ON c.id = 1;
CREATE OR REPLACE VIEW vista_profesores_enmascarado AS
SELECT 
    p.idprofesor,
    p.nombre,
    p.apellidos,
    d.nombre AS departamento,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(p.email_cifrado, c.clave) AS CHAR), 3),
        '*****@',
        SUBSTRING_INDEX(CAST(AES_DECRYPT(p.email_cifrado, c.clave) AS CHAR), '@', -1)
    ) AS email_enmascarado
FROM PROFESOR p
JOIN DEPARTAMENTO d ON p.iddepartamento = d.iddepto
JOIN CLAVE_MAESTRA c ON c.id = 1;
CREATE OR REPLACE VIEW vista_mis_calificaciones AS
SELECT 
    cal.idalumno, 
    e.nombre AS nombre_alumno,
    a.nombre AS asignatura, 
    cal.nota, 
    cal.convocatoria
FROM CALIFICACION cal
JOIN ESTUDIANTE e ON cal.idalumno = e.idalumno
JOIN ASIGNATURA a ON cal.idasignatura = a.idasignatura
JOIN CLAVE_MAESTRA c ON c.id = 1
WHERE CAST(AES_DECRYPT(e.email_cifrado, c.clave) AS CHAR) = SUBSTRING_INDEX(USER(), '@', 2);
CREATE OR REPLACE VIEW vista_clases_profesor AS
SELECT 
    cl.idclase, 
    p.idprofesor,
    a.nombre AS asignatura, 
    cl.curso, 
    cl.aula
FROM CLASE cl
JOIN PROFESOR p ON cl.idprofesor = p.idprofesor
JOIN ASIGNATURA a ON cl.idasignatura = a.idasignatura
JOIN CLAVE_MAESTRA c ON c.id = 1
WHERE CAST(AES_DECRYPT(p.email_cifrado, c.clave) AS CHAR) = SUBSTRING_INDEX(USER(), '@', 2);
GRANT SELECT ON gestion_academica.vista_estudiantes_enmascarado TO 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_profesores_enmascarado TO 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_profesores_enmascarado TO 'rol_estudiante';
GRANT SELECT ON gestion_academica.vista_estudiantes_enmascarado TO 'rol_profesor';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'rol_estudiante', 'rol_profesor', 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_mis_calificaciones TO 'rol_estudiante';
GRANT SELECT ON gestion_academica.vista_estudiantes_publico TO 'rol_estudiante';
GRANT SELECT ON gestion_academica.vista_profesores_enmascarado TO 'rol_estudiante';

GRANT SELECT ON gestion_academica.vista_clases_profesor TO 'rol_profesor';
GRANT SELECT ON gestion_academica.vista_profesores_info TO 'rol_profesor';
GRANT SELECT ON gestion_academica.vista_estudiantes_enmascarado TO 'rol_profesor';

GRANT SELECT ON gestion_academica.vista_estudiantes_publico TO 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_profesores_info TO 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_estudiantes_enmascarado TO 'rol_administrativo';
GRANT SELECT ON gestion_academica.vista_profesores_enmascarado TO 'rol_administrativo';
GRANT SELECT, INSERT, UPDATE ON gestion_academica.ACTIVO TO 'rol_administrativo';
FLUSH PRIVILEGES;
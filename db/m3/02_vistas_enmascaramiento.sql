USE gestion_academica;
-- Las vistas no admiten variables (error 1351): esta función devuelve @clave_aes de la sesión
DROP FUNCTION IF EXISTS fn_clave_aes;
CREATE FUNCTION fn_clave_aes() RETURNS VARCHAR(100)
    NOT DETERMINISTIC NO SQL
    RETURN @clave_aes;
CREATE OR REPLACE VIEW vista_estudiantes_enmascarado AS
SELECT 
    idalumno,
    nombre,
    apellido,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(email_cifrado, fn_clave_aes()) AS CHAR), 2),
        '*****@',
        SUBSTRING_INDEX(CAST(AES_DECRYPT(email_cifrado, fn_clave_aes()) AS CHAR), '@', -1)
    ) AS email_enmascarado,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(cumpleanos_cifrado, fn_clave_aes()) AS CHAR), 4),
        '-**-**'
    ) AS anio_nacimiento_enmascarado,
    fechaalta
FROM ESTUDIANTE;
CREATE OR REPLACE VIEW vista_profesores_enmascarado AS
SELECT 
    p.idprofesor,
    p.nombre,
    p.apellidos,
    d.nombre AS departamento,
    CONCAT(
        LEFT(CAST(AES_DECRYPT(p.email_cifrado, fn_clave_aes()) AS CHAR), 3),
        '*****@',
        SUBSTRING_INDEX(CAST(AES_DECRYPT(p.email_cifrado, fn_clave_aes()) AS CHAR), '@', -1)
    ) AS email_enmascarado
FROM PROFESOR p
JOIN DEPARTAMENTO d ON p.iddepartamento = d.iddepto;
CREATE OR REPLACE VIEW vista_mis_calificaciones AS
SELECT 
    c.idalumno, 
    e.nombre AS nombre_alumno,
    a.nombre AS asignatura, 
    c.nota, 
    c.convocatoria
FROM CALIFICACION c
JOIN ESTUDIANTE e ON c.idalumno = e.idalumno
JOIN ASIGNATURA a ON c.idasignatura = a.idasignatura
WHERE CAST(AES_DECRYPT(e.email_cifrado, fn_clave_aes()) AS CHAR) = SUBSTRING_INDEX(USER(), '@', 2);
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
WHERE CAST(AES_DECRYPT(p.email_cifrado, fn_clave_aes()) AS CHAR) = SUBSTRING_INDEX(USER(), '@', 2);
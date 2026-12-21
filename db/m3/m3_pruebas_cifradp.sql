USE gestion_academica;
SELECT idalumno, nombre, apellido, email_cifrado, cumpleanos_cifrado 
FROM ESTUDIANTE LIMIT 5;
SELECT * FROM vista_estudiantes_enmascarado LIMIT 5;
SELECT * FROM vista_profesores_enmascarado LIMIT 5;
SELECT 
    e.idalumno, 
    e.nombre, 
    CAST(AES_DECRYPT(e.email_cifrado, c.clave) AS CHAR) AS email_descifrado,
    CAST(AES_DECRYPT(e.cumpleanos_cifrado, c.clave) AS CHAR) AS cumpleanos_descifrado
FROM ESTUDIANTE e
JOIN CLAVE_MAESTRA c ON c.id = 1
LIMIT 5;
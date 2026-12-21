USE gestion_academica;
CREATE TABLE IF NOT EXISTS USUARIO_APP (
    idusuario INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('estudiante', 'profesor', 'administrativo') NOT NULL,
    id_referencia INT NOT NULL
);
CREATE TABLE IF NOT EXISTS CLAVE_MAESTRA (
    id INT PRIMARY KEY,
    clave VARCHAR(64) NOT NULL
);
INSERT IGNORE INTO CLAVE_MAESTRA (id, clave) 
VALUES (1, SHA2(UUID(), 256));
ALTER TABLE ESTUDIANTE
    ADD COLUMN email_cifrado VARBINARY(255),
    ADD COLUMN cumpleanos_cifrado VARBINARY(255);
ALTER TABLE PROFESOR
    ADD COLUMN email_cifrado VARBINARY(255);
UPDATE ESTUDIANTE e
JOIN CLAVE_MAESTRA c ON c.id = 1
SET e.email_cifrado = AES_ENCRYPT(e.email, c.clave),
    e.cumpleanos_cifrado = AES_ENCRYPT(CAST(e.cumpleanos AS CHAR), c.clave)
WHERE e.email IS NOT NULL;
UPDATE PROFESOR p
JOIN CLAVE_MAESTRA c ON c.id = 1
SET p.email_cifrado = AES_ENCRYPT(p.email, c.clave)
WHERE p.email IS NOT NULL;
ALTER TABLE ESTUDIANTE
    DROP COLUMN email,
    DROP COLUMN cumpleanos;
ALTER TABLE PROFESOR
    DROP COLUMN email;
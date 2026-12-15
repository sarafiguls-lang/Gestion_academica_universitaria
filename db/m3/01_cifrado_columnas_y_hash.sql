USE gestion_academica;
CREATE TABLE IF NOT EXISTS USUARIO_APP (
    idusuario INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('estudiante', 'profesor', 'administrativo') NOT NULL,
    id_referencia INT NOT NULL
);
ALTER TABLE ESTUDIANTE
    ADD COLUMN email_cifrado VARBINARY(255),
    ADD COLUMN cumpleanos_cifrado VARBINARY(255);
ALTER TABLE PROFESOR
    ADD COLUMN email_cifrado VARBINARY(255);
UPDATE ESTUDIANTE
SET email_cifrado = AES_ENCRYPT(email, @clave_aes),
    cumpleanos_cifrado = AES_ENCRYPT(CAST(cumpleanos AS CHAR), @clave_aes)
WHERE email IS NOT NULL;
UPDATE PROFESOR
SET email_cifrado = AES_ENCRYPT(email, @clave_aes)
WHERE email IS NOT NULL;
ALTER TABLE ESTUDIANTE
    DROP COLUMN email,
    DROP COLUMN cumpleanos;
ALTER TABLE PROFESOR
    DROP COLUMN email;

-- Cuenta con la que se conecta la aplicación (mínimo privilegio).
-- Contraseña aleatoria: copiarla en APP_DB_PASSWORD del .env
CREATE USER IF NOT EXISTS 'app_uni'@'172.18.0.1' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT ON gestion_academica.ESTUDIANTE   TO 'app_uni'@'172.18.0.1';
GRANT SELECT ON gestion_academica.ASIGNATURA   TO 'app_uni'@'172.18.0.1';
GRANT SELECT ON gestion_academica.CLASE        TO 'app_uni'@'172.18.0.1';
GRANT SELECT ON gestion_academica.CALIFICACION TO 'app_uni'@'172.18.0.1';
GRANT SELECT ON gestion_academica.ACTIVO       TO 'app_uni'@'172.18.0.1';
GRANT UPDATE (nota) ON gestion_academica.CALIFICACION TO 'app_uni'@'172.18.0.1';
GRANT UPDATE (estado, fecha_baja) ON gestion_academica.ACTIVO TO 'app_uni'@'172.18.0.1';
GRANT SELECT, INSERT, UPDATE (password_hash) ON gestion_academica.USUARIO_APP TO 'app_uni'@'172.18.0.1';

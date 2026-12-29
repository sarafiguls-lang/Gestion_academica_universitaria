USE master;
GO
IF DB_ID(N'gestion_academica') IS NULL
BEGIN
    CREATE DATABASE gestion_academica;
END
GO
USE gestion_academica;
GO
IF OBJECT_ID(N'dbo.CALIFICACION', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CALIFICACION (
        idnota INT IDENTITY(1,1) PRIMARY KEY,
        idalumno INT NOT NULL,
        idasignatura INT NOT NULL,
        nota DECIMAL(4,2) NOT NULL,
        convocatoria VARCHAR(30) NOT NULL
    );
END
GO
IF OBJECT_ID(N'dbo.ACTIVO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ACTIVO (
        idactivo INT IDENTITY(1,1) PRIMARY KEY,
        idalumno INT NOT NULL,
        id_titulacion INT NOT NULL,
        fechaalta DATE NOT NULL,
        fecha_baja DATE NULL,
        estado VARCHAR(20) NOT NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.CALIFICACION)
BEGIN
    INSERT INTO dbo.CALIFICACION (idalumno, idasignatura, nota, convocatoria)
    VALUES
        (1, 1, 7.50, 'Ordinaria'),
        (2, 1, 8.25, 'Ordinaria'),
        (3, 2, 4.75, 'Ordinaria');
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ACTIVO)
BEGIN
    INSERT INTO dbo.ACTIVO (idalumno, id_titulacion, fechaalta, fecha_baja, estado)
    VALUES
        (1, 1, '2025-09-15', NULL, 'Activo'),
        (2, 1, '2025-09-15', NULL, 'Activo'),
        (3, 2, '2025-09-16', '2026-01-20', 'Baja');
END
GO
USE master;
GO
IF EXISTS (SELECT 1 FROM sys.server_audit_specifications WHERE name = N'Spec_Servidor_GestionAcademica')
BEGIN
    ALTER SERVER AUDIT SPECIFICATION Spec_Servidor_GestionAcademica WITH (STATE = OFF);
    DROP SERVER AUDIT SPECIFICATION Spec_Servidor_GestionAcademica;
END
GO
IF EXISTS (SELECT 1 FROM sys.server_audits WHERE name = N'Audit_GestionAcademica')
BEGIN
    ALTER SERVER AUDIT Audit_GestionAcademica WITH (STATE = OFF);
    DROP SERVER AUDIT Audit_GestionAcademica;
END
GO
CREATE SERVER AUDIT Audit_GestionAcademica
TO FILE (
    FILEPATH = '/var/opt/mssql/data/',
    MAXSIZE = 50 MB,
    MAX_ROLLOVER_FILES = 5,
    RESERVE_DISK_SPACE = OFF
)
WITH (
    QUEUE_DELAY = 1000,
    ON_FAILURE = CONTINUE
);
GO
CREATE SERVER AUDIT SPECIFICATION Spec_Servidor_GestionAcademica
FOR SERVER AUDIT Audit_GestionAcademica
    ADD (FAILED_LOGIN_GROUP),
    ADD (SUCCESSFUL_LOGIN_GROUP)
WITH (STATE = ON);
GO
ALTER SERVER AUDIT Audit_GestionAcademica WITH (STATE = ON);
GO
USE gestion_academica;
GO
IF EXISTS (SELECT 1 FROM sys.database_audit_specifications WHERE name = N'Spec_BD_GestionAcademica')
BEGIN
    ALTER DATABASE AUDIT SPECIFICATION Spec_BD_GestionAcademica WITH (STATE = OFF);
    DROP DATABASE AUDIT SPECIFICATION Spec_BD_GestionAcademica;
END
GO
CREATE DATABASE AUDIT SPECIFICATION Spec_BD_GestionAcademica
FOR SERVER AUDIT Audit_GestionAcademica
    ADD (SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.CALIFICACION BY PUBLIC)
WITH (STATE = ON);
GO
USE master;
GO
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'usr_solo_lectura')
    DROP LOGIN usr_solo_lectura;
GO
CREATE LOGIN usr_solo_lectura WITH PASSWORD = N'SoloLecturaUni2026!#', CHECK_POLICY = ON;
GO
USE gestion_academica;
GO
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'usr_solo_lectura')
    DROP USER usr_solo_lectura;
GO
CREATE USER usr_solo_lectura FOR LOGIN usr_solo_lectura;
GRANT SELECT ON OBJECT::dbo.CALIFICACION TO usr_solo_lectura;
GO
SELECT idnota, idalumno, nota FROM dbo.CALIFICACION;
UPDATE dbo.CALIFICACION SET nota = 8.50 WHERE idnota = 1;
GO
EXECUTE AS USER = 'usr_solo_lectura';
SELECT idnota, nota FROM dbo.CALIFICACION;
UPDATE dbo.CALIFICACION SET nota = 10.00 WHERE idnota = 1;
REVERT;
GO
-- 6c) Prueba de LOGIN FALLIDO (ejecutar desde terminal con sqlcmd y clave errónea): sqlcmd -S localhost -U usr_solo_lectura -P ClaveErronea2026!# -C
WAITFOR DELAY '00:00:02';
SELECT 
    event_time,
    action_id,
    succeeded,
    session_server_principal_name,
    database_name,
    object_name,
    statement
FROM sys.fn_get_audit_file('/var/opt/mssql/data/*.sqlaudit', DEFAULT, DEFAULT)
ORDER BY event_time DESC;
GO

Base de Datos Universitaria — gestion_academica

Este proyecto consiste en una base de datos para la gestión académica de una universidad, utilizando MySQL 8, Docker y Python.

La base de datos tiene 8 tablas relacionadas y 780 registros ficticios generados con Python y Faker.

1. Requisitos

Docker Desktop

MySQL Workbench

Python 3.11 o superior y Faker (solo si se quieren generar los datos otra vez)

2. Iniciar la base de datos

Primero, hacer una copia del archivo .env.example, cambiarle el nombre a .env y poner una contraseña de root.

Abrir una terminal dentro de la carpeta del proyecto y ejecutar:

docker compose up -d --build

Esto inicia MySQL dentro de Docker con la configuración segura de db/mysql-conf/hardening.cnf.

3. Crear el administrador (solo la primera vez)

Root solo puede entrar desde dentro del contenedor. Ejecutar:

docker compose exec mysql mysql -uroot -p

Escribir la contraseña de root del .env y pegar las 2 líneas de db/m2/00_admin.sql.

MySQL muestra una contraseña aleatoria para admin_uni. Guardarla y salir con exit.

4. Conectar con MySQL

Abrir MySQL Workbench y crear una conexión con estos datos:

Host: 127.0.0.1

Puerto: 3307

Usuario: admin_uni

Contraseña: la del paso 3

5. Crear las tablas y cargar los datos

Abrir y ejecutar en MySQL Workbench, en este orden:

db/schema.sql (crea las 8 tablas)

db/02_datos_sinteticos.sql (carga los 780 registros)

6. Bastionado y control de acceso (M2)

Ejecutar en MySQL Workbench como admin_uni, en este orden y cada uno en una pestaña nueva:

db/m2/bastionado_y_politica.sql

db/m2/vistas_seguridad.sql

db/m2/roles_y_rbac.sql

Para probar los permisos, conectarse con cada usuario de prueba y ejecutar su parte de db/m2/pruebas_rbac.sql. No ejecutarlo como admin_uni porque cambiaría datos.

Las capturas de M2 están en db/m2/evidencias

7. Comprobar que funciona

Ejecutar estas consultas en MySQL Workbench:

USE gestion_academica;
SHOW TABLES;
SELECT COUNT(*) FROM ESTUDIANTE;
SELECT COUNT(*) FROM CALIFICACION;

Deberían aparecer 8 tablas, 150 estudiantes y 320 calificaciones

8. Archivos del proyecto

docker-compose.yml — Inicia MySQL con Docker

.env.example — Ejemplo de configuración

db/Dockerfile y db/mysql-conf/hardening.cnf — Configuración segura de MySQL

db/schema.sql — Crea las tablas

db/generar_datos.py — Genera los datos ficticios

db/02_datos_sinteticos.sql — Contiene los registros generados

db/m1 — Transacciones y evidencias de M1

db/m2 — Scripts de bastionado y RBAC, y evidencias de M2

docs — Informes en PDF

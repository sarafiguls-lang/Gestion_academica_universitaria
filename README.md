# Base de Datos Universitaria — gestion_academica

Gestión académica universitaria con MySQL 8 (Docker) y una aplicación web en Python (Flask).
8 tablas relacionadas y 780 registros ficticios generados con Faker.

Requisitos: Docker Desktop, MySQL Workbench y Python 3.11+.

## Puesta en marcha

Todos los comandos se ejecutan en una terminal dentro de la carpeta del proyecto.

**1. Configuración.** Copiar `.env.example` como `.env` y rellenar `MYSQL_ROOT_PASSWORD`,
`CLAVE_AES` y `FLASK_SECRET_KEY` (inventar cadenas largas). `APP_DB_PASSWORD` se rellena en el paso 4.
El `.env` está en `.gitignore` y no se sube a GitHub.

**2. Arrancar MySQL.**

```
docker compose up -d --build
```

**3. Crear el administrador** (solo la primera vez). Entrar como root dentro del contenedor,
pegar las 2 líneas de `db/m2/00_admin.sql` y guardar la contraseña aleatoria de `admin_uni`:

```
docker compose exec mysql mysql -uroot -p
```

**4. Cargar los scripts SQL.** Ya vienen dentro del contenedor unidos en `/sql/todo.sql`
(esquema, datos, M2 y M3). Se cargan con un solo comando; al final muestra la contraseña de
`app_uni`, que hay que copiar en `APP_DB_PASSWORD` del `.env`:

```
docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --init-command="SET @clave_aes=\"$CLAVE_AES\"" gestion_academica < /sql/todo.sql'
```

Solo se ejecuta **una vez**. Para empezar de cero: `docker compose down -v` y volver al paso 2.

**5. Ejecutar la aplicación.**

```
pip install -r requirements.txt
python app/crear_usuarios.py    # solo la primera vez: crea los usuarios con bcrypt
python app/main.py
```

Abrir **http://127.0.0.1:5000**. Los errores internos se guardan en `app/app.log`.

## Usuarios de prueba

| Rol | Usuario | Funcionalidades |
|-----|---------|-----------------|
| estudiante | alumno1 | Ver sus notas |
| profesor | profesor1 | Ver y modificar notas de sus asignaturas |
| administrativo | secretaria1 | Buscar estudiantes y cambiar el estado de matrículas |

Todos pueden cambiar su contraseña. La contraseña de cada uno es la que se elige al ejecutar
`crear_usuarios.py` (en la BD solo se guarda el hash bcrypt). Los usuarios y roles de MySQL (M2)
están en `db/m2/`.

## Ramas

- `main` — versión segura (consultas parametrizadas, validación, bcrypt, errores controlados).
- `vulnerable` — versión vulnerable a inyección SQL, solo para las pruebas de explotación.

## Estructura

- `db/` — esquema y datos (M0), transacciones (M1), bastionado y RBAC (M2), cifrado y cuenta de la app (M3).
- `app/` — aplicación web Flask: `main.py` (rutas), `consultas.py` (funciones SQL), `templates/`, `static/`.
- `docs/` — informes en PDF.

import getpass

import bcrypt

from db import conectar

# (usuario, rol, id_referencia): idalumno o idprofesor según el rol
USUARIOS_PRUEBA = [
    ("alumno1", "estudiante", 1),
    ("profesor1", "profesor", 1),
    ("secretaria1", "administrativo", 0),
]


def main():
    conexion = conectar()
    cursor = conexion.cursor()

    for usuario, rol, id_ref in USUARIOS_PRUEBA:
        password = getpass.getpass(f"Contraseña para {usuario} ({rol}): ")
        hash_pw = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
        cursor.execute(
            "INSERT INTO USUARIO_APP (username, password_hash, rol, id_referencia) "
            "VALUES (%s, %s, %s, %s) "
            "ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash)",
            (usuario, hash_pw, rol, id_ref),
        )
        print(f"  {usuario} creado.")

    conexion.commit()
    cursor.close()
    conexion.close()


if __name__ == "__main__":
    main()

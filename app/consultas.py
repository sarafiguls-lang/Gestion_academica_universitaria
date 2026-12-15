import re

import bcrypt

ESTADOS_VALIDOS = ("Activo", "Baja", "Finalizado")


def validar_usuario(texto):
    return re.fullmatch(r"[A-Za-z0-9_.@-]{3,50}", texto) is not None


def validar_apellido(texto):
    return re.fullmatch(r"[A-Za-zÀ-ÿñÑ' -]{1,50}", texto) is not None


def leer_entero(texto):
    texto = texto.strip()
    return int(texto) if texto.isdigit() else None


def leer_nota(texto):
    try:
        nota = float(texto.strip().replace(",", "."))
    except ValueError:
        return None
    return round(nota, 2) if 0 <= nota <= 10 else None


def consultar(conexion, sql, parametros):
    cursor = conexion.cursor()
    cursor.execute(sql, parametros)
    filas = cursor.fetchall()
    cursor.close()
    return filas


def modificar(conexion, sql, parametros):
    cursor = conexion.cursor()
    cursor.execute(sql, parametros)
    conexion.commit()
    filas = cursor.rowcount
    cursor.close()
    return filas


def login(conexion, usuario, password):
    if not validar_usuario(usuario):
        return None
    filas = consultar(
        conexion,
        "SELECT idusuario, password_hash, rol, id_referencia "
        "FROM USUARIO_APP WHERE username = %s",
        (usuario,),
    )
    if filas and bcrypt.checkpw(password.encode(), filas[0][1].encode()):
        idusuario, _, rol, id_referencia = filas[0]
        return {"idusuario": idusuario, "usuario": usuario, "rol": rol, "id_referencia": id_referencia}
    return None


def notas_estudiante(conexion, idalumno):
    return consultar(
        conexion,
        "SELECT a.nombre, c.nota, c.convocatoria "
        "FROM CALIFICACION c JOIN ASIGNATURA a ON c.idasignatura = a.idasignatura "
        "WHERE c.idalumno = %s",
        (idalumno,),
    )


def notas_profesor(conexion, idprofesor):
    return consultar(
        conexion,
        "SELECT c.idnota, e.nombre, e.apellido, a.nombre, c.nota "
        "FROM CALIFICACION c "
        "JOIN ESTUDIANTE e ON c.idalumno = e.idalumno "
        "JOIN ASIGNATURA a ON c.idasignatura = a.idasignatura "
        "WHERE c.idasignatura IN (SELECT idasignatura FROM CLASE WHERE idprofesor = %s) "
        "ORDER BY a.nombre",
        (idprofesor,),
    )


def modificar_nota(conexion, idprofesor, idnota, nota):
    # Solo notas de asignaturas que imparte el profesor
    return modificar(
        conexion,
        "UPDATE CALIFICACION SET nota = %s "
        "WHERE idnota = %s "
        "AND idasignatura IN (SELECT idasignatura FROM CLASE WHERE idprofesor = %s)",
        (nota, idnota, idprofesor),
    )


def buscar_estudiantes(conexion, apellido):
    return consultar(
        conexion,
        "SELECT idalumno, nombre, apellido, fechaalta FROM ESTUDIANTE "
        "WHERE apellido LIKE %s",
        ("%" + apellido + "%",),
    )


def cambiar_estado_matricula(conexion, idalumno, estado):
    return modificar(
        conexion,
        "UPDATE ACTIVO SET estado = %s, "
        "fecha_baja = IF(%s = 'Activo', NULL, CURDATE()) "
        "WHERE idalumno = %s",
        (estado, estado, idalumno),
    )


def cambiar_password(conexion, idusuario, nueva):
    # bcrypt genera un salt aleatorio y lo guarda dentro del hash
    hash_nuevo = bcrypt.hashpw(nueva.encode(), bcrypt.gensalt()).decode()
    return modificar(
        conexion,
        "UPDATE USUARIO_APP SET password_hash = %s WHERE idusuario = %s",
        (hash_nuevo, idusuario),
    )

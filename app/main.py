import logging
import os
from functools import wraps
from pathlib import Path

import mysql.connector
from flask import Flask, flash, redirect, render_template, request, session, url_for

import consultas
from db import conectar

logging.basicConfig(
    filename=Path(__file__).resolve().parent / "app.log",
    level=logging.ERROR,
    format="%(asctime)s %(levelname)s %(message)s",
)

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY")
if not app.secret_key:
    raise SystemExit("Falta FLASK_SECRET_KEY en el .env")

MAX_INTENTOS = 3


def ejecutar(funcion, *args):
    conexion = conectar()
    try:
        return funcion(conexion, *args)
    finally:
        conexion.close()


def requiere_rol(*roles):
    def decorador(vista):
        @wraps(vista)
        def envoltura(*args, **kwargs):
            if session.get("rol") not in roles:
                return redirect(url_for("login"))
            return vista(*args, **kwargs)
        return envoltura
    return decorador


@app.errorhandler(mysql.connector.Error)
def error_bd(error):
    # El detalle va al log; el usuario solo ve un mensaje genérico
    logging.error("Error de base de datos", exc_info=error)
    return render_template("error.html"), 500


@app.route("/")
def inicio():
    return redirect(url_for("panel" if "rol" in session else "login"))


@app.route("/panel")
@requiere_rol("estudiante", "profesor", "administrativo")
def panel():
    return render_template("panel.html")


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        if session.get("intentos", 0) >= MAX_INTENTOS:
            flash("Demasiados intentos fallidos.")
            return render_template("login.html")

        usuario = ejecutar(consultas.login, request.form["usuario"].strip(), request.form["password"])
        if usuario:
            session.clear()
            session.update(usuario)
            return redirect(url_for("inicio"))

        session["intentos"] = session.get("intentos", 0) + 1
        flash("Usuario o contraseña incorrectos.")
    return render_template("login.html")


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


@app.route("/notas")
@requiere_rol("estudiante")
def notas():
    filas = ejecutar(consultas.notas_estudiante, session["id_referencia"])
    return render_template("notas.html", filas=filas)


@app.route("/profesor", methods=["GET", "POST"])
@requiere_rol("profesor")
def profesor():
    if request.method == "POST":
        idnota = consultas.leer_entero(request.form["idnota"])
        nota = consultas.leer_nota(request.form["nota"])
        if idnota is None or nota is None:
            flash("El ID debe ser un número y la nota estar entre 0 y 10.")
        elif ejecutar(consultas.modificar_nota, session["id_referencia"], idnota, nota):
            flash("Nota actualizada.")
        else:
            flash("No existe esa nota o no es de una asignatura tuya.")
        return redirect(url_for("profesor"))

    filas = ejecutar(consultas.notas_profesor, session["id_referencia"])
    return render_template("profesor.html", filas=filas)


@app.route("/secretaria", methods=["GET", "POST"])
@requiere_rol("administrativo")
def secretaria():
    if request.method == "POST":
        idalumno = consultas.leer_entero(request.form["idalumno"])
        estado = request.form["estado"]
        if idalumno is None or estado not in consultas.ESTADOS_VALIDOS:
            flash("Datos no válidos.")
        elif ejecutar(consultas.cambiar_estado_matricula, idalumno, estado):
            flash("Matrícula actualizada.")
        else:
            flash("No se ha encontrado la matrícula (o ya tenía ese estado).")
        return redirect(url_for("secretaria"))

    apellido = request.args.get("apellido", "").strip()
    filas = None
    if apellido:
        if consultas.validar_apellido(apellido):
            filas = ejecutar(consultas.buscar_estudiantes, apellido)
        else:
            flash("Apellido no válido: solo se permiten letras y espacios.")
    return render_template(
        "secretaria.html", apellido=apellido, filas=filas, estados=consultas.ESTADOS_VALIDOS
    )


@app.route("/password", methods=["GET", "POST"])
@requiere_rol("estudiante", "profesor", "administrativo")
def password():
    if request.method == "POST":
        nueva = request.form["nueva"]
        if len(nueva) < 8:
            flash("La contraseña debe tener al menos 8 caracteres.")
        elif nueva != request.form["repetir"]:
            flash("Las contraseñas no coinciden.")
        else:
            ejecutar(consultas.cambiar_password, session["idusuario"], nueva)
            flash("Contraseña cambiada.")
        return redirect(url_for("password"))
    return render_template("password.html")


if __name__ == "__main__":
    puerto = int(os.getenv("APP_PORT", "5000"))
    print(f"Aplicación abierta en http://127.0.0.1:{puerto}  (puerto {puerto}, Ctrl+C para parar)")
    app.run(host="127.0.0.1", port=puerto, debug=False)

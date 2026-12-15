FROM mysql:8.0

COPY mysql-conf/hardening.cnf /etc/mysql/conf.d/hardening.cnf
RUN chmod 644 /etc/mysql/conf.d/hardening.cnf

# Los scripts SQL viajan dentro de la imagen, en /sql
COPY schema.sql 02_datos_sinteticos.sql /sql/
COPY m2/bastionado_y_politica.sql m2/vistas_seguridad.sql m2/roles_y_rbac.sql /sql/m2/
COPY m3/01_cifrado_columnas_y_hash.sql m3/02_vistas_enmascaramiento.sql \
     m3/03_cifrado_reposo_innodb.sql /sql/m3/

# Un único fichero con todo en orden, para cargarlo de una vez con "<"
RUN cat /sql/schema.sql \
        /sql/02_datos_sinteticos.sql \
        /sql/m2/bastionado_y_politica.sql \
        /sql/m2/vistas_seguridad.sql \
        /sql/m2/roles_y_rbac.sql \
        /sql/m3/01_cifrado_columnas_y_hash.sql \
        /sql/m3/02_vistas_enmascaramiento.sql \
        /sql/m3/03_cifrado_reposo_innodb.sql > /sql/todo.sql

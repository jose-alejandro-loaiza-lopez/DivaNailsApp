# Política de privacidad — Diva Nails

Diva Nails es una aplicación de escritorio **offline**. No envía datos a
servidores externos ni requiere conexión a internet para funcionar.

## Datos que almacena

La aplicación guarda localmente:

- Citas, clientes, servicios, manicuristas y pagos.
- Gastos fijos, gastos variables y pagos registrados.
- Datos del negocio usados en la certificación PDF y en el XLSX de ingresos.
- Preferencias de tema, rutas y anchos de columnas.
- Copias de seguridad de la base de datos.
- Registros técnicos de fallos operativos.

## Dónde se almacenan

- Base de datos: carpeta de soporte de la aplicación o carpeta personalizada
  configurada por el usuario.
- Copias de seguridad: subcarpeta `Backups` junto a la base de datos.
- Registros de fallos: subcarpeta `logs` junto a la base de datos.
- Exportaciones CSV, PDF y XLSX: carpeta configurada en Ajustes.

## Finalidad

Los datos se usan exclusivamente para la operación del spa: agenda, clientes,
servicios, comisiones, gastos y reportes de caja e ingresos.

## Compartición

La aplicación no comparte datos automáticamente. El usuario es responsable de
las copias de seguridad y archivos CSV, PDF o XLSX que decida mover o compartir.

## Seguridad

- La base de datos actualmente **no está cifrada**.
- Los backups se verifican con `PRAGMA integrity_check` antes de restaurarse.
- Se recomienda mantener el equipo protegido con contraseña y limitar el acceso
  a la carpeta de la base de datos.
- El cifrado de la base de datos/backups es una mejora futura y no está
  implementado en esta versión.

## Conservación y eliminación

El usuario controla la base de datos y sus copias. Para eliminar todos los
datos, debe borrar el archivo `diva_nails.db` y las carpetas `Backups`/`logs`
asociadas, después de cerrar la aplicación.

## Contacto

Proyecto académico/portafolio de José Alejandro Loaiza López.

# Diva Nails

[**English**](README.md) | [Español](README.es.md)

Aplicación de escritorio para la gestión de un spa de uñas. Permite registrar citas, clientes, servicios, manicuristas, reportes de caja, gastos fijos y variables, e ingresos reales del negocio.

Versión actual: **1.6.4+20**.

## Tecnologías

- Flutter (Desktop - Windows)
- SQLite (sqflite_common_ffi)
- SharedPreferences
- FilePicker
- Excel export (CSV)
- PDF generation (`pdf`)

## Funcionalidades

- **Registro**: Citas diarias con hora, cliente, servicios, manicurista, pagos
- **Clientes**: CRUD con búsqueda, cumpleaños, ubicación
- **Servicios**: CRUD de servicios con precios
- **Manicuristas**: CRUD con porcentaje de ganancia
- **Caja**: Reportes semanales o por rango de fechas, exportación a Excel
- **Gastos**: Dashboard de gastos fijos y variables, próximos pagos e historial
- **Ingresos**: Ingreso neto del negocio después de manicuristas y gastos, con PDF formal tamaño carta para bancos
- **Ajustes**: Modo oscuro, idioma, color de tema, rutas de base de datos, copias de seguridad, restauración, diagnóstico y registro de fallos
- **Desplazamiento**: Movimiento suave y animado con la rueda del ratón en listas, tablas y diálogos
- **Validaciones**: Pagos negativos, adicionales negativos como descuento, cumpleaños reales, servicios duplicados y porcentajes 0-100
- **Protección**: Aviso de cambios sin guardar al cambiar de pestaña o cerrar la app
- **Integridad**: Diagnóstico de huérfanos, trigger constraints y verificación completa

## Arquitectura

El proyecto está dividido en capas (`domain`, `application`, `data` y
presentación) con patrón Repository e inyección de dependencias. Consulta
[ARCHITECTURE.md](ARCHITECTURE.md) para el detalle y la estrategia de
compatibilidad de bases de datos.

## Documentación

- [ARCHITECTURE.md](ARCHITECTURE.md): capas, patrones y compatibilidad de BD.
- [APP_REVIEW.md](APP_REVIEW.md): revisión técnica, prioridades y roadmap.
- [PRIVACY.md](PRIVACY.md): almacenamiento local y política de privacidad.

## Pruebas

```bash
flutter test
flutter analyze
flutter build windows --release
```

La suite automatizada contiene actualmente **167 pruebas** más **2 benchmarks**.
Las bases de datos de versiones anteriores se migran automáticamente. Una base
v2 se reconstruye completamente al esquema normalizado actual (v6) y se eliminan
las columnas JSON antiguas; no hace falta exportar ni importar manualmente.

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
```

### Instalador

Un tag como `v1.6.4` dispara el workflow de Windows para generar un ZIP portable
y un instalador Inno Setup. La firma se ejecuta automáticamente si los secretos
del certificado están configurados.

```powershell
# Construcción local del instalador (requiere Inno Setup)
iscc /DMyAppVersion=1.6.4 installer\diva_nails.iss
```

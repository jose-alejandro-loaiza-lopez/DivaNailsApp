# Diva Nails

[**English**](README.md) | [Español](README.es.md)

Aplicación de escritorio para la gestión de un spa de uñas. Permite registrar citas, clientes, servicios, manicuristas y generar reportes de caja.

Versión actual: **1.3.1+7**.

## Tecnologías

- Flutter (Desktop - Windows)
- SQLite (sqflite_common_ffi)
- SharedPreferences
- FilePicker
- Excel export (CSV)

## Funcionalidades

- **Registro**: Citas diarias con hora, cliente, servicios, manicurista, pagos
- **Clientes**: CRUD con búsqueda, cumpleaños, ubicación
- **Servicios**: CRUD de servicios con precios
- **Manicuristas**: CRUD con porcentaje de ganancia
- **Caja**: Reportes semanales o por rango de fechas, exportación a Excel
- **Ajustes**: Modo oscuro, color de tema, rutas de base de datos, copias de seguridad, restauración y registro de fallos
- **Validaciones**: Pagos negativos, adicionales negativos, cumpleaños reales y porcentajes 0–100

## Arquitectura

El proyecto está dividido en capas (`domain`, `application`, `data` y
presentación) con patrón Repository e inyección de dependencias. Consulta
[ARCHITECTURE.md](ARCHITECTURE.md) para el detalle y la estrategia de
compatibilidad de bases de datos.

## Documentación

- [ARCHITECTURE.md](ARCHITECTURE.md): capas, patrones y compatibilidad de BD.
- [APP_REVIEW.md](APP_REVIEW.md): revisión técnica, prioridades y roadmap.

## Pruebas

```bash
flutter test
flutter analyze
flutter build windows --release
```

La suite automatizada contiene actualmente **103 pruebas** más **2 benchmarks**.
Las bases de datos de versiones anteriores se abren y actualizan
automáticamente; no hace falta exportar ni importar manualmente.

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
```

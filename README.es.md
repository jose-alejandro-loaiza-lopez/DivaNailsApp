# Diva Nails

[**English**](README.md) | [Español](README.es.md)

Aplicación de escritorio para la gestión de un spa de uñas. Permite registrar citas, clientes, servicios, manicuristas, reportes de caja, gastos fijos y variables, e ingresos reales del negocio.

Versión actual: **1.8.0+24**.

## Tecnologías

- Flutter (Desktop - Windows)
- SQLite (sqflite_common_ffi)
- SharedPreferences
- FilePicker
- Excel export (CSV y XLSX)
- PDF generation (`pdf`)
- Escritor XLSX propio sobre `archive`

## Funcionalidades

- **Registro**: Citas diarias con hora, cliente, servicios, manicurista, pagos
- **Clientes**: CRUD con búsqueda, cumpleaños, ubicación
- **Servicios**: CRUD de servicios con precios
- **Manicuristas**: CRUD con porcentaje de ganancia
- **Caja**: Dashboard semanal o por rango con tarjetas KPI, reparto del ingreso, avance de cobros, medios de pago y detalle por manicurista; exportación a Excel
- **Gastos**: Dashboard de gastos fijos y variables con tarjetas KPI, gráficos, próximos pagos, vencidos e historial con los pagos más recientes primero; los gastos variables permiten indicar precio unitario y cantidad de unidades (total = precio unitario × unidades)
- **Ingresos**: Dashboard del ingreso neto del negocio con facturado, recaudado, por recaudar, remuneración del personal, gastos y margen; incluye gráficos de evolución y distribución
- **Certificación PDF**: Documento formal tamaño carta para bancos en Colombia, con encabezado del negocio, NIT, destinatario, período, detalle de ingresos y egresos, valor en letras y firmas del representante legal y del contador público
- **Exportación XLSX**: Libro con hojas de resumen, ingresos detallados, gastos detallados y personal, ordenado por fecha
- **Ajustes**: Modo oscuro, idioma, color de tema, navegación, PIN de seguridad, rutas de base de datos, copias de seguridad, restauración, diagnóstico y registro persistente de errores
- **Validaciones**: Pagos negativos, adicionales negativos como descuento, cumpleaños reales, servicios duplicados y porcentajes 0-100
- **Protección**: Aviso de cambios sin guardar al cambiar de pestaña o cerrar la app; PIN opcional para Caja, Gastos e Ingresos configurable en Ajustes > Seguridad, desbloqueado durante la sesión hasta cerrar la app
- **Integridad**: Diagnóstico de huérfanos, trigger constraints y verificación completa
- **Desplazamiento**: Movimiento suave y animado con la rueda del ratón en listas, tablas y diálogos
- **Navegación configurable**: Posición inferior o lateral elegida en Ajustes, aplicada siempre sin importar el ancho de la ventana
- **Título de ventana**: Barra de título nativa con el color del tema (Windows 11; modo oscuro como respaldo en Windows 10)
- **Ajustes reorganizados**: Secciones de Apariencia, Seguridad, Datos y almacenamiento, Mantenimiento e Información
- **Diseño responsive**: Contenido adaptable y navegación según la preferencia del usuario

## Arquitectura

- `lib/domain/`: entidades y reglas de negocio puras.
- `lib/application/`: casos de uso y servicios de aplicación.
- `lib/data/`: repositorios SQLite y migraciones.
- `lib/screens/`: pantallas y controladores por funcionalidad.
- `lib/widgets/`: widgets reutilizables, gráficos del dashboard y scroll suave.
- `lib/l10n/`: archivos ARB en español e inglés.

Consulta [ARCHITECTURE.md](ARCHITECTURE.md) para el diseño completo y el
esquema. Las notas de versión están en [GitHub Releases](https://github.com/jose-alejandro-loaiza-lopez/DivaNailsApp/releases).

## Pruebas

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
flutter analyze
```

La suite automatizada contiene actualmente **204 pruebas** más **2 benchmarks**.
La cobertura se valida en CI con un mínimo de 70%.

## Compilación

```powershell
flutter pub get
flutter build windows --release
```

### Instalador

Un tag como `v1.8.0` dispara el workflow de Windows para generar un ZIP portable
y un instalador Inno Setup. La firma se ejecuta automáticamente si los secretos
del certificado están configurados.

```powershell
# Construcción local del instalador (requiere Inno Setup)
iscc /DMyAppVersion=1.8.0 installer\diva_nails.iss
```

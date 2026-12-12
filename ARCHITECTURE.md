# Arquitectura de Diva Nails

Este documento describe cómo está organizado el proyecto después de la
refactorización. El objetivo es que la interfaz, las reglas de negocio y el
acceso a SQLite puedan evolucionar por separado sin romper las bases de datos
existentes.

## Capas

```
lib/
├── domain/                 # Núcleo: no depende de Flutter ni de SQLite
│   ├── entities/           # Appointment, Client, Manicurist, Service
│   ├── repositories/       # Contratos (interfaces) de persistencia
│   └── services/           # Reglas puras: cálculos, fechas, validaciones
├── application/            # Casos de uso y orquestación
│   ├── app_container.dart  # Composition root / inyección de dependencias
│   └── services/           # ClientService, ScheduleService, StatsService...
├── data/                   # Implementaciones concretas
│   ├── database/           # Apertura, esquema, migraciones, backups
│   └── repositories/       # Implementaciones SQLite de los contratos
├── screens/                # Presentación (widgets y estado de UI)
├── widgets/                # Componentes reutilizables
├── services/               # Preferencias y tema (infraestructura de UI)
├── models/                 # Shim de compatibilidad para imports antiguos
└── utils/                  # Utilidades de presentación
```

La dirección de dependencias es:

```
screens ──▶ application ──▶ domain ◀── data
```

- `domain` no importa Flutter, `sqflite` ni `shared_preferences`.
- `application` depende de interfaces de `domain`.
- `data` implementa esas interfaces con SQLite.
- `screens` solo habla con servicios de `application`. No ejecuta SQL.

## Patrones aplicados

| Patrón | Dónde se usa |
|---|---|
| Repository | `domain/repositories` + `data/repositories` |
| Dependency Injection / Composition Root | `AppContainer` |
| Service Layer / Use Cases | `application/services` |
| Domain Services | `stats_calculator`, `iso_week`, `validators`, `client_birthday` |
| Presentation State | `StatsController` y `AppointmentColumnWidths` |
| Facade / Compatibility shim | `lib/models/*.dart` reexporta las entidades |

## Compatibilidad de base de datos

La aplicación conserva el archivo `diva_nails.db` y las tablas históricas. El
esquema se actualiza en sitio, sin exportar ni formatear la base:

- La versión de esquema actual es `3`.
- Las tablas y columnas originales (`appointments`, `clients`, `services`,
  `manicurists`) se mantienen intactas.
- La versión 3 añade `appointment_services` y `appointment_payments` para
  normalizar servicios y pagos. Los datos se copian desde el JSON legado
  (`service_ids`, `payment_data`) durante la migración.
- Las columnas JSON legadas se siguen escribiendo y se usan como fallback si
  una cita antigua aún no tiene filas normalizadas.
- Se conservan `onCreate`, `onUpgrade`, la reparación de `clients` y los
  índices de `appointments`.
- La migración de `clients` es más robusta: copia columnas explícitas, por lo
  que acepta bases antiguas sin `last_name` o con `phone NOT NULL`.
- La migración de `clients` se ejecuta dentro de una transacción y recupera
  una migración interrumpida antes del rename.
- La ruta personalizada y la copia del archivo al cambiar de carpeta se
  mantienen mediante `DatabaseLocationService`.
- Los backups diarios por día de la semana se crean con `VACUUM INTO`, se
  verifican con `PRAGMA quick_check` y pueden restaurarse desde Ajustes. Antes
  de restaurar se conserva una copia `.before_restore.db`.

Por tanto, una instalación existente puede actualizar la aplicación sin
exportar, importar ni formatear la base de datos. Abrir una base de datos nueva
con una versión mucho más antigua de la app no está garantizado (downgrade).

## Estado actual

- Versión de aplicación: `1.3.0+6`.
- Versión de esquema SQLite: `3`.
- Suite automatizada: **86 pruebas** de dominio, aplicación, repositorios,
  migraciones, copias de seguridad, integración, widgets y controladores.
- Integración continua: workflow de Windows en `.github/workflows/windows.yml`.
- Revisión técnica y backlog priorizado: [APP_REVIEW.md](APP_REVIEW.md).

## Dinero y precisión

`Money` representa importes en **centavos** y se usa para pagos, totales,
comisiones y comparaciones. La base de datos sigue guardando `REAL` para
mantener compatibilidad; la conversión se hace al leer y escribir. La UI sigue
recibiendo `double` para no romper los widgets existentes.

## Eventos y rendimiento

- `AppData` mantiene una revisión por dominio (`appointments`, `clients`,
  `services`, `manicurists`). Cada pantalla procesa solo los dominios que le
  afectan.
- `DataChangeTracker` evita recargas por cambios irrelevantes.
- `ScheduleService` y `StatsService` cachean catálogos y ejecutan lecturas
  independientes en paralelo con `Future.wait`.
- Los formularios evitan escrituras cuando una fila no cambió.
- `StatsController` memoiza el cálculo de caja y descarta respuestas antiguas.
- La exportación CSV escapa separadores, comillas, saltos de línea y fórmulas de
  hoja de cálculo.

## Pruebas

```bash
flutter test
flutter analyze
```

Cobertura principal:

- Cálculos de caja, comisiones y medios de pago en centavos.
- Semanas ISO-8601 (incluye años de 53 semanas).
- Orden de citas, cumpleaños y filtros de clientes.
- Validación y normalización de entradas.
- Servicios de aplicación con repositorios falsos.
- Exportación CSV segura.
- Repositorios SQLite reales en memoria.
- Tablas normalizadas y fallback al JSON legado.
- Migración de una base de datos legada conservando los datos.
- Recuperación de migraciones interrumpidas.
- Copias de seguridad consistentes y restauración.
- Cambio de carpeta de la base de datos.
- Navegación de períodos en Caja.
- Comportamiento de los divisores de columnas del Registro.
- Flujo completo cliente → cita → caja → CSV.
- Widget de navegación por fecha.

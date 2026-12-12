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

La refactorización **no cambia el esquema** ni el archivo `diva_nails.db`:

- La versión de SQLite sigue siendo `2`.
- Las tablas y columnas son idénticas a la versión anterior.
- Se conservan `onCreate`, `onUpgrade`, la reparación de `clients` y los
  índices de `appointments`.
- La migración de `clients` es más robusta: copia columnas explícitas, por lo
  que acepta bases antiguas sin `last_name` o con `phone NOT NULL`.
- La ruta personalizada y la copia del archivo al cambiar de carpeta se
  mantienen mediante `DatabaseLocationService`.
- Los backups diarios por día de la semana se mantienen en
  `DatabaseBackupService`.

Por tanto, una instalación existente puede actualizar la aplicación sin
exportar, importar ni formatear la base de datos.

## Estado actual

- Versión de aplicación: `1.2.0+5`.
- Versión de esquema SQLite: `2` (sin cambios respecto a releases anteriores).
- Suite automatizada: **64 pruebas** de dominio, aplicación, repositorios,
  migraciones y controladores.
- Revisión técnica y backlog priorizado: [APP_REVIEW.md](APP_REVIEW.md).

## Eventos de datos

`AppData` sigue siendo el bus ligero de notificaciones para las pantallas. Al
guardar o borrar datos se notifica a las pantallas suscritas para que refresquen
su información. Una mejora futura es reemplazar las notificaciones globales por
eventos tipados o invalidación selectiva por entidad.

## Pruebas

```bash
flutter test
flutter analyze
```

Cobertura principal:

- Cálculos de caja, comisiones y medios de pago.
- Semanas ISO-8601 (incluye años de 53 semanas).
- Orden de citas, cumpleaños y filtros de clientes.
- Validación y normalización de entradas.
- Servicios de aplicación con repositorios falsos.
- Exportación CSV.
- Repositorios SQLite reales en memoria.
- Migración de una base de datos legada conservando los datos.
- Recuperación de migraciones interrumpidas.
- Cambio de carpeta de la base de datos.
- Navegación de períodos en Caja.
- Comportamiento de los divisores de columnas del Registro.

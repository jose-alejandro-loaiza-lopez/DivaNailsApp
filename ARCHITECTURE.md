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
| Dependency Injection / Composition Root | `AppContainer` + inyección por constructor en pantallas |
| Service Layer / Use Cases | `application/services` |
| Domain Services | `stats_calculator`, `iso_week`, `validators`, `client_birthday` |
| Presentation State | `StatsController`, `AppointmentColumnWidths`, `UnsavedChangesGuard` |
| Localization | `lib/l10n/*.arb` + `AppLocalizations` |

## Compatibilidad de base de datos

La aplicación conserva el archivo `diva_nails.db` y las tablas históricas. El
esquema se actualiza en sitio, sin exportar ni formatear la base:

- La versión de esquema actual es `8`.
- Las tablas y columnas originales (`appointments`, `clients`, `services`,
  `manicurists`) se mantienen, pero `appointments` ya **no contiene**
  `service_ids` ni `payment_data`.
- La migración v5 reconstruye `appointments`, `appointment_services` y
  `appointment_payments` en una transacción, copia los datos desde el JSON de
  v2 o desde las tablas normalizadas de v3/v4, y elimina el esquema anterior.
- La versión 6 elimina los triggers que rechazaban adicionales negativos: el
  adicional negativo se permite como descuento. Los triggers que bloquean
  precios de servicios y pagos negativos se conservan.
- La versión 7 agrega de forma aditiva:
  - `fixed_expenses`: definición de gastos recurrentes y calendario;
  - `fixed_expense_payments`: pagos reales por ocurrencia;
  - `variable_expenses`: gastos puntuales como insumos;
  - `business_profile`: datos legales usados en el PDF formal.
- La versión 8 agrega `quantity` (entero, mínimo 1, valor por defecto 1) a
  `variable_expenses`. Las filas existentes conservan su valor como precio
  unitario de una sola unidad, por lo que sus totales no cambian.
- Las nuevas tablas no modifican las tablas existentes. Las migraciones
  v2/v5/v6/v7 se encadenan hasta v8.
- Se conservan `onCreate`, `onUpgrade`, la reparación de `clients` y los
  índices de `appointments`.
- La migración de `clients` es más robusta: copia columnas explícitas, por lo
  que acepta bases antiguas sin `last_name` o con `phone NOT NULL`.
- La migración de `clients` se ejecuta dentro de una transacción y recupera
  una migración interrumpida antes del rename.
- La ruta personalizada y la copia del archivo al cambiar de carpeta se
  mantienen mediante `DatabaseLocationService`.
- Los backups diarios por día de la semana se crean con `VACUUM INTO`, se
  verifican con `PRAGMA integrity_check` y pueden restaurarse desde Ajustes.
  Antes de restaurar se conserva una copia `.before_restore.db`.
- Ajustes incluye un diagnóstico de integridad que detecta huérfanos,
  duplicados y valores históricos problemáticos.

Por tanto, una instalación existente puede actualizar la aplicación sin
exportar, importar ni formatear la base de datos. Abrir una base de datos nueva
con una versión mucho más antigua de la app no está garantizado (downgrade).

## Estado actual

- Versión de aplicación: `1.8.0+24`.
- Versión de esquema SQLite: `8`.
- Suite automatizada: **220 pruebas** + **2 benchmarks** de rendimiento.
- Cobertura de líneas: ~82.2% (umbral de CI: 70%). El cálculo excluye los
  getters generados de `lib/l10n/generated/`; el resto del código sí se mide.
- Integración continua: workflow de Windows en `.github/workflows/windows.yml`.
- Registro de errores: `<carpeta de la BD>/logs/errors.log` (o el directorio de
  soporte de la aplicación si la base está en otra ruta).
- Notas de versión y cambios publicados: [GitHub Releases](https://github.com/jose-alejandro-loaiza-lopez/DivaNailsApp/releases).

## Validaciones de negocio

Política implementada sin eliminar la libertad de dejar campos opcionales en
blanco:

- El adicional en blanco equivale a `0`; los valores negativos se permiten como
  descuento.
- Los pagos pueden quedar en blanco o en `0`; los negativos se rechazan.
- Los sobrepagos se permiten con una advertencia visible en el diálogo.
- Si un rango de Caja queda invertido, `Desde` y `Hasta` se intercambian.
- Los cumpleaños deben existir en el calendario (se acepta 29 de febrero).
- No se puede repetir el mismo servicio dentro de una cita.
- El porcentaje de ganancia debe estar entre `0` y `100`.
- Los gastos fijos deben tener un calendario coherente: día semanal, dos días
  quincenales distintos o un día mensual.
- Los pagos de gastos fijos no pueden duplicar una misma ocurrencia.
- Un gasto fijo con pagos registrados no se elimina; se desactiva para conservar
  el historial.
- Los gastos variables registran al menos una unidad y el valor total es el
  precio unitario multiplicado por la cantidad de unidades.

## Gastos e ingresos del negocio

### Gastos

`ExpensesScreen` es un dashboard, no una tabla editable. Muestra tarjetas de
totales, próximos pagos, vencidos e historial reciente. Los formularios se
abren en diálogos y las acciones se delegan a `ExpenseService`.

- `RecurringExpenseSchedule` calcula ocurrencias semanales, quincenales
  (dos pagos al mes) y mensuales, con ajuste al último día del mes.
- `FixedExpense` guarda la definición y el valor estimado.
- `FixedExpensePayment` guarda el pago real con su ocurrencia y fecha de pago.
- `VariableExpense` guarda nombre, descripción, fecha, valor unitario y
  cantidad de unidades (`quantity`, por defecto 1). El total del gasto es
  `amountCents × quantity`; el historial, el dashboard y los reportes usan ese
  total y muestran el desglose de unidades y precio unitario cuando aplica.
- Las ocurrencias futuras no se almacenan; se calculan bajo demanda.
- `ExpenseHistoryItem.newestFirst` ordena por fecha descendente y, cuando la
  fecha coincide, por `created_at` descendente y luego por `id` descendente.
  Así el último pago registrado aparece primero tanto en el dashboard como en
  el historial completo.

### Ingresos

`BusinessIncomeScreen` es un dashboard con tarjetas KPI, gráfico de barras
agrupadas (facturado vs. recaudado), dona de distribución, ranking de
remuneración por persona, resumen compacto del período y barra de recaudo. El
desglose extenso de gastos se retiró de la vista para priorizar el resumen; el
detalle vive en el XLSX y en el histórico de Gastos.

`BusinessFinanceReport.incomeLines` contiene el detalle por cita (fecha, cliente,
servicios, personal, facturado, recaudado y saldo), ordenado por fecha. Ese
detalle alimenta los gráficos y la exportación XLSX. El cálculo sigue siendo
puro y en centavos:

```text
ingreso neto = ingreso facturado - remuneración del personal
               - gastos fijos pagados - gastos variables
```

La pantalla es responsive: dos columnas desde 980 px y una columna por debajo.
El shell usa `NavigationRail` desde 960 px y `NavigationBar` en anchos menores.

### Certificación de ingresos para Colombia

`BusinessIncomePdfService` genera una certificación formal tamaño carta siguiendo
las recomendaciones del Consejo Técnico de la Contaduría Pública (Concepto 0011
de 2023) y la Ley 43 de 1990:

- Membrete del negocio: razón social, NIT, representante, dirección, ciudad,
  teléfono y correo.
- Destinatario **A quien interese** y lugar/fecha de expedición.
- Título **Certificación de ingresos y egresos**.
- Párrafo introductorio con negocio, identificación y período certificado.
- Ingresos: facturado, recaudado y saldo por recaudar.
- Egresos: remuneración del personal, gastos fijos, gastos variables y total.
- Resultado: ingreso neto, margen neto y promedio mensual de ingresos.
- Valor en letras en español o inglés.
- Bloques de firma para representante legal y contador público.
- Nota de alcance y responsabilidad.

No se imprimen citas ni citas sin manicurista. El documento prioriza una sola
página carta con el resumen; los anexos detallados se entregan en XLSX. Usa
Roboto incluida en `Assets/fonts/` para tildes y caracteres especiales.

Referencias consultadas: Concepto 0011 de 2023 del CTCP/CIJUF, Ley 43 de 1990 y
guías de certificación de ingresos para bancos en Colombia (Actualícese,
Gerencie). La firma del contador público debe ser diligenciada por un profesional
con tarjeta profesional vigente; la aplicación no sustituye su juicio ni su
verificación de soportes.

### Exportación XLSX

`BusinessIncomeXlsxService` genera un libro OOXML con `XlsxWorkbook`, un escritor
propio sobre `archive`. No se usa el paquete `excel` porque exige una versión de
`xml` incompatible con la que requiere `pdf`.

Hojas del libro:

- **Resumen**: datos del negocio, período, moneda, totales y margen.
- **Ingresos**: fecha, cliente, servicios, personal, facturado, recaudado y saldo.
- **Gastos**: fecha, tipo (fijo/variable), concepto, descripción, valor
  unitario, unidades y valor total. Los gastos fijos dejan vacías las columnas
  de valor unitario y unidades.
- **Personal**: nombre, facturado, porcentaje y remuneración.

Los detalles se ordenan por fecha ascendente. Las hojas usan encabezados
congelados, filtros automáticos y formatos de moneda, fecha y porcentaje.

## Errores y registros

- Las pantallas muestran un estado de error con botón **Reintentar**.
- Si falla un backup o una restauración, se escribe una entrada en
  `<carpeta de la BD>/logs/errors.log` con fecha, operación, error y stack.
- Ajustes muestra el último fallo y permite abrir el registro.
- El arranque avisa si la copia de seguridad falló.

## Rendimiento y benchmarks

Los benchmarks se excluyen de la suite normal y del CI:

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
```

Referencia local con datos sintéticos:

- Estadísticas de caja con 10.000 citas: ~47 ms.
- Estadísticas de caja con 100.000 citas: ~70 ms.
- Exportación CSV de 10.000 filas: ~650 ms.

Los valores dependen del equipo y deben compararse entre ejecuciones.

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

## Inyección de dependencias y estado

- `MainScreen` construye las pantallas pasando `AppContainer` y `AppData`.
- Cada pantalla acepta dependencias opcionales por constructor y usa los
  singletons solo como fallback, lo que facilita pruebas aisladas.
- `AppData` mantiene revisiones por dominio y `DataChangeTracker` evita
  recargas irrelevantes.

## Fechas

- `dateOnly` normaliza todas las fechas de negocio a año/mes/día.
- La persistencia SQL usa el mismo formato `yyyy-MM-dd`.
- Las semanas ISO se calculan aparte y se convierten a fecha local antes de
  mostrarse.

## Cambios sin guardar

- `UnsavedChangesGuard` registra verificadores de las pantallas editables.
- Al cambiar de pestaña o cerrar la aplicación se solicita confirmación si hay
  ediciones pendientes.
- En escritorio se intercepta el cierre con `AppLifecycleListener`.

## Accesibilidad

- Las celdas y acciones principales usan `Semantics` con etiquetas.
- Los botones de eliminar/guardar son `IconButton` con tooltip y foco.
- La barra de fecha expone una acción semántica para seleccionar fecha.
- Queda pendiente una auditoría completa de navegación por teclado en tablas.

## Navegación y apariencia

- `NavigationSettingsService` persiste `bottom` o `side` en
  `SharedPreferences`. El valor por defecto es `bottom`.
- `MainScreen` usa siempre la posición elegida, sin puntos de corte por ancho.
- `WindowTitleBarService` pinta la barra de título nativa con el color de tema
  seleccionado usando DWM. Windows 11 admite color de título, texto y borde;
  Windows 10 solo admite el modo oscuro, que se aplica como respaldo. La
  llamada se omite en pruebas y en plataformas que no son Windows.
- Ajustes se organiza en cinco secciones responsive: Apariencia, Seguridad,
  Datos y almacenamiento, Mantenimiento e Información. En anchos amplios usa
  dos columnas y un ancho máximo de 1240 px.
- `PinSettingsService` persiste en `SharedPreferences` si la protección está
  activa y un hash SHA-256 con sal del PIN (4 a 6 dígitos). `MainScreen`
  consulta `locksTab` antes de cambiar a Caja, Gastos o Ingresos (índices
  4, 5 y 6) y muestra `showPinVerificationDialog` (`widgets/pin_dialogs.dart`).
  Cancelar o fallar el PIN mantiene la pestaña actual. Al verificar el PIN se
  llama a `unlockSession`: las pestañas protegidas quedan desbloqueadas hasta
  que la app se cierre; al inicio o al recargar preferencias se vuelve a pedir.
  Los diálogos de configuración y cambio permiten mostrar u ocultar el PIN con
  un botón de visibilidad.

## Caja

`StatsScreen` conserva la navegación semanal o por rango y delega el cálculo a
`PeriodStats`. `StatsSummary` es solo presentación responsive:

- tarjetas KPI: bruto, citas, ticket promedio, pagado, pendiente y ganancia;
- reparto del ingreso en dona y avance de cobros del período;
- medios de pago con barras proporcionales;
- detalle por manicurista en tarjetas con bruto, porcentaje y neto;
- exportación a Excel.

En anchos angostos los bloques se apilan; en anchos amplios usan dos columnas.
`PeriodStats.appointmentCount` cuenta todas las citas del período, tengan o no
manicurista asignada, y `averageTicket` se calcula en centavos.

## Registro de errores

- `AppLogger` escribe `logs/errors.log` junto a la base de datos (o en el
  directorio de soporte si no puede resolverla). Registra errores de UI,
  `FlutterError.onError` y `PlatformDispatcher.onError`.
- `ErrorHandler.show` conserva el mensaje amigable y la copia al portapapeles,
  pero además persiste el error con su stack trace.
- Ajustes > Mantenimiento permite abrir el archivo de log.
- `DatabaseFailureLog` sigue registrando fallos de backup/restauración en el
  mismo archivo cuando la base está en la ruta predeterminada.

## Desplazamiento con rueda del ratón

- `lib/widgets/smooth_scroll.dart` define `SmoothScrollController`, un
  `ScrollController` cuya `ScrollPosition` intercepta `pointerScroll` y anima
  hacia el destino con `animateTo` (160 ms, `easeOutCubic`).
- Los deltas consecutivos se acumulan sobre el destino pendiente, de modo que
  girar la rueda rápido no pierde desplazamiento.
- `SmoothSingleChildScrollView` encapsula un `SingleChildScrollView` con su
  propio controlador para diálogos y formularios.
- Se aplica a las pantallas principales, tablas, listas de selección,
  historiales y diálogos. El desplazamiento táctil, las barras y los atajos de
  teclado conservan su comportamiento nativo.

## Seguridad y privacidad

- `PRIVACY.md` documenta el almacenamiento local, backups, logs y CSV.
- La base de datos **no está cifrada** (SQLCipher no está implementado).
- El PIN opcional de Ajustes > Seguridad se guarda como hash con sal, pero
  protege solo la navegación a Caja, Gastos e Ingresos; Ajustes sigue
  accesible sin PIN.
- Las rutas de base de datos y exportación se validan como carpetas escribibles.
- Los errores inesperados muestran un mensaje genérico; el detalle se copia al
  portapapeles para soporte.

## Localización

- `lib/l10n/app_es.arb` y `app_en.arb` contienen navegación, títulos, acciones
  comunes, encabezados de tablas, Caja y Ajustes.
- `LocaleService` persiste el idioma y Ajustes permite cambiarlo.
- `TranslationService` traduce mensajes dinámicos de validación y notificaciones.
- La migración del resto de textos específicos de pantalla queda como tarea
  incremental.

## Distribución

- `installer/diva_nails.iss` genera un instalador Inno Setup.
- El workflow de tags produce ZIP portable + instalador y publica un release.
- La firma se ejecuta si existen `WINDOWS_CERTIFICATE_BASE64` y
  `WINDOWS_CERTIFICATE_PASSWORD`.
- CI publica cobertura y exige un mínimo de 70%.

## Pruebas

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
flutter analyze
```

Cobertura principal:

- Cálculos de caja, comisiones y medios de pago en centavos.
- Semanas ISO-8601 (incluye años de 53 semanas).
- Orden de citas, cumpleaños y filtros de clientes.
- Validación y normalización de entradas.
- Validaciones de adicionales, pagos, cumpleaños, servicios duplicados y
  porcentajes.
- Servicios de aplicación con repositorios falsos.
- Exportación CSV segura.
- Registro persistente de fallos de backup/restauración.
- Repositorios SQLite reales en memoria.
- Tablas normalizadas y fallback al JSON legado.
- Migración de una base de datos legada conservando los datos.
- Recuperación de migraciones interrumpidas.
- Copias de seguridad consistentes y restauración.
- Cambio de carpeta de la base de datos.
- Navegación de períodos en Caja y corrección automática de rangos invertidos.
- Comportamiento de los divisores de columnas del Registro.
- Flujo completo cliente → cita → caja → CSV.
- Widgets de navegación, pagos, cumpleaños y reintento de errores.
- Benchmarks de estadísticas y exportación.

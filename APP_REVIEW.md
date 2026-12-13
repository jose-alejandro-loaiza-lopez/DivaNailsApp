# Revisión general de Diva Nails

Fecha: 2026-12-13

Alcance: arquitectura, rendimiento, acceso a datos, robustez, seguridad, UX,
pruebas y distribución.

> **Método:** revisión estática del código actual. No se ejecutó un perfil de
> CPU/memoria ni benchmarks con datos de producción. Las mejoras de rendimiento
> deben validarse con Flutter DevTools y mediciones antes/después.

## Estado de implementación (actualización 2026-12-12)

Se implementó el backlog de alta prioridad y la mayor parte del resto:

- Robustez de entidades: parseo defensivo de JSON, fechas y campos faltantes.
- `copyWith` con limpieza explícita de `clientId`/`manicuristId`.
- CSV con escaping completo y mitigación de fórmulas.
- `Money` en centavos para cálculos financieros.
- Esquema SQLite v7 con tablas normalizadas, migración completa desde v2, eliminación del JSON legado y tablas de gastos/perfil del negocio.
- Escrituras omitidas cuando una fila no cambió.
- Actualizaciones SQLite condicionales y menos recorridos de citas.
- Eventos por dominio, caché de catálogos, lecturas en paralelo y request IDs.
- Backups consistentes con `VACUUM INTO`, verificación y restauración.
- Migración de `clients` transaccional con recuperación de interrupciones.
- CI de Windows, pruebas de integración y pruebas de widgets.
- Suite ampliada a **204 pruebas** + **2 benchmarks**.
- Desplazamiento suave y animado con la rueda del ratón en pantallas, tablas,
  listas y diálogos.
- Dashboard de Caja renovado con KPI, reparto del ingreso, avance de cobros,
  medios de pago, detalle por manicurista y exportación.
- Dashboard de gastos fijos/variables con tarjetas KPI, gráficos de tendencia y
  composición, próximos pagos, vencidos e historial.
- Dashboard de ingresos con facturado, recaudado, por recaudar, remuneración del
  personal, gastos, margen, gráficos y resumen compacto.
- Certificación PDF tamaño carta para bancos en Colombia, con membrete, NIT,
  destinatario, período, valor en letras y firmas de representante y contador.
- Exportación XLSX detallada con hojas de resumen, ingresos, gastos y personal,
  ordenada por fecha.
- Navegación configurable (inferior o lateral) desde Ajustes, persistida y
  aplicada sin importar el ancho de la ventana.
- Barra de título nativa con el color del tema en Windows 11 y modo oscuro como
  respaldo en Windows 10.
- Ajustes reorganizado en Apariencia, Datos y almacenamiento, Mantenimiento e
  Información, con layout responsive de dos columnas.
- Gestión de gastos fijos activos e inactivos desde el dashboard.
- Ingresos reales del negocio y PDF formal tamaño carta para bancos.
- Validaciones de negocio:
  - adicional negativo permitido como descuento;
  - pagos negativos rechazados y sobrepago permitido con aviso;
  - rango de Caja invertido se corrige automáticamente;
  - cumpleaños validado contra el calendario;
  - servicios duplicados rechazados;
  - ganancia de manicurista limitada a `0..100`.
- Estados de error con botón **Reintentar** en las pantallas principales.
- Registro persistente de fallos de backup/restauración en
  `<carpeta de la BD>/logs/errors.log`.
- Aviso visible al arrancar y en Ajustes si falló el backup.
- Benchmarks de caja y CSV.
- Corrección del workflow de Windows (`unzip`, cobertura y exclusión de
  benchmarks).
- Verificación completa con `PRAGMA integrity_check`.
- Diagnóstico de huérfanos, duplicados y valores históricos.
- Triggers de base de datos para bloquear precios de servicios y pagos
  negativos; el adicional negativo se permite desde el esquema v6.
- Inyección de `AppContainer`/`AppData` por constructor en las pantallas.
- Aviso de cambios sin guardar al cambiar de pestaña o cerrar.
- Fechas normalizadas como date-only.
- Accesibilidad base con Semantics, tooltips y foco en acciones.
- Servicio de rutas de exportación separado de `ThemeService`.
- `ThemeService` tolerante a preferencias corruptas.
- Eliminación de los shims de `lib/models/`.
- Política de privacidad (`PRIVACY.md`), validación de rutas y errores técnicos
  secundarios.
- Registro persistente de errores de UI y plataforma en `logs/errors.log`, con
  acceso desde Ajustes > Mantenimiento.
- Corrección del registro de citas en días sin datos: la lista del día siempre
  es mutable para poder agregar la primera cita sin excepciones.
- Cobertura de ~82.5% con umbral de 70% en CI (sin contar los getters generados
  de localización).
- Pruebas de widget, concurrencia, golden y triggers.
- Instalador Inno Setup, ZIP portable, workflow de tags, firma opcional y
  publicación automática de releases.
- Localización base español/inglés con selector de idioma, navegación, encabezados, Caja, Ajustes y mensajes dinámicos.

Pendiente o recomendado para siguientes iteraciones:

- Migrar el resto de textos específicos de pantalla a `.arb` (la base y la
  navegación ya están localizadas).
- Auditoría completa de navegación por teclado en tablas y diálogos.
- Cifrado de BD/backups: descartado explícitamente por decisión de producto.
- Retención/carpeta configurable de backups: descartado.
- Benchmarks de UI completa a gran escala: descartado.



---

## 1. Resumen ejecutivo

La aplicación está en buen estado: es funcional, offline, con arquitectura por
capas, repositorios, servicios de aplicación y **204 pruebas automatizadas** más
**2 benchmarks**. La base de datos conserva compatibilidad y existe cobertura
para migraciones.

Los principales riesgos ya no son estructurales, sino de **robustez de datos,
consultas repetidas y escrituras innecesarias**. Los quick wins con mejor
relación impacto/esfuerzo son:

1. Hacer robusta la lectura de entidades (JSON nulo/malformado y fechas).
2. Corregir `Appointment.copyWith` para poder limpiar IDs opcionales.
3. Escapar correctamente el CSV exportado.
4. Evitar recargas globales en cada cambio de pestaña.
5. Evitar guardados cuando no hay cambios y escrituras masivas innecesarias.
6. Serializar consultas independientes en paralelo y cachear catálogos.
7. Hacer backups consistentes con SQLite (`VACUUM INTO`).
8. Añadir pruebas de widgets/integración y CI en Windows.

**Veredicto:** buena base para producción local. Antes de crecer en usuarios o
volumen de datos conviene resolver los puntos P0/P1 de este documento.

---

## 2. Lo que está bien

- **Separación por capas:** `domain`, `application`, `data` y presentación.
- **Patrón Repository:** la UI no ejecuta SQL.
- **Composition root:** `AppContainer` centraliza el cableado de dependencias.
- **Reglas puras testeables:** estadísticas, semanas ISO, validaciones y fechas.
- **Compatibilidad de BD:** versión `2`, tablas y columnas estables; pruebas de
  migración y recuperación de migraciones interrumpidas.
- **Transacciones** en actualizaciones que tocan varias tablas.
- **Buen comportamiento histórico:** al borrar cliente o manicurista se conserva
  el nombre/teléfono denormalizado en las citas.
- **Suite de tests:** 64 pruebas, incluidos repositorios SQLite en memoria.
- **Offline-first:** no depende de red para operar.

---

## 3. Hallazgos prioritarios

| Prioridad | Tema | Ubicación | Impacto | Esfuerzo |
|---|---|---|---|---|
| P0 | Lectura JSON no defensiva | `domain/entities/appointment.dart` | Alto | Bajo |
| P0 | `copyWith` no puede limpiar IDs | `domain/entities/appointment.dart` | Medio/alto | Bajo |
| P0 | CSV sin escaping completo | `application/services/report_service.dart` | Alto | Bajo |
| P0 | Backups/copias del archivo abierto | `data/database/*` | Alto | Medio |
| P1 | Recargas globales por `AppData` | `services/app_data.dart`, `main.dart` | Alto | Medio |
| P1 | Guardados sin cambios | `screens/*` | Medio/alto | Bajo |
| P1 | Reescritura masiva de citas | `data/repositories/*` | Alto | Bajo/medio |
| P1 | Consultas secuenciales | `application/services/*` | Medio | Bajo |
| P1 | Posibles cargas fuera de orden | `screens/appointments/*` | Medio/alto | Bajo |
| P1 | Cálculo de estadísticas en cada build | `screens/stats/*` | Medio | Bajo |
| P2 | Dinero con `double` | entidades y estadísticas | Medio/alto | Medio |
| P2 | Datos JSON denormalizados | `appointments.service_ids/payment_data` | Alto a futuro | Alto |
| P2 | Sin CI ni pruebas de integración | repo | Medio | Bajo/medio |

---

## 4. Robustez y correctness

### 4.1 Lectura de entidades sin validación (P0)

`Appointment.fromMap` asume que:

- `service_ids` y `payment_data` existen y contienen JSON válido.
- Cada elemento tiene el tipo esperado.
- `date` tiene formato `yyyy-MM-dd`.
- `total_price` no es nulo.

Una fila antigua, incompleta o corrupta puede impedir abrir Registro o Caja.

**Recomendación:**

- Parseo defensivo con fallback a listas vacías.
- Validar `date`, `time`, montos y tipos.
- Registrar el error con el ID de la fila sin romper toda la pantalla.
- Añadir pruebas para `null`, `''`, JSON inválido, campos faltantes y fechas
  inválidas.

### 4.2 `Appointment.copyWith` no permite limpiar valores opcionales (P0)

Actualmente `clientId: clientId ?? this.clientId` y lo equivalente para
`manicuristId` impiden asignar `null` explícitamente.

Es un problema latente si se agrega “Sin cliente” o “Sin manicurista”, o si se
corrige una asociación existente.

**Recomendación:** usar un sentinel (`_undefined`), parámetros `clearClient` /
`clearManicurist`, o un objeto `AppointmentDraft`. Añadir pruebas específicas.

### 4.3 Exportación CSV (P0)

El CSV actual no escapa todos los campos:

- `;`, comillas dobles o saltos de línea en nombre, servicios o descripción
  pueden romper columnas/filas.
- Servicios se entrecomillan, pero no se duplican comillas internas.
- En Excel, valores que empiezan por `=`, `+`, `-` o `@` pueden interpretarse
  como fórmulas.

**Recomendación:** una única función `csvEscape()` para todos los campos,
probarla y considerar prefijo `'` para mitigar formula injection. Mantener BOM
para compatibilidad con Excel.

### 4.4 Cargas asíncronas fuera de orden (P1)

`StatsController` ya usa un request ID, pero Registro y otras pantallas pueden
lanzar varias cargas seguidas. Si una respuesta antigua llega después, puede
sobrescribir datos más recientes.

**Recomendación:** aplicar el mismo patrón de generación/request ID en
`AppointmentsScreen`, `ClientsScreen`, `ServicesScreen` y `ManicuristsScreen`.

### 4.5 Validaciones de negocio

Conviene decidir y probar reglas para:

- Adicional negativo como descuento (permitido y probado).
- Pagos negativos o superiores al total.
- Rangos donde `Desde > Hasta`.
- Fechas de cumpleaños inválidas.
- Servicios duplicados dentro de una cita.
- Porcentajes de manicurista fuera de `0..100` (hoy solo se valida que sea
  número).

---

## 5. Rendimiento y optimización

### 5.1 Recargas globales en cada cambio de pestaña (P1)

`MainScreen.onDestinationSelected` llama a `AppData.notifyChanged()`. Varias
pantallas escuchan ese mismo evento y vuelven a consultar SQLite, aunque no
hayan cambiado los datos.

También ocurre tras guardar: una edición puede disparar recargas en varias
pantallas a la vez.

**Recomendación:**

- Eventos tipados: `clientsChanged`, `servicesChanged`,
  `manicuristsChanged`, `appointmentsChanged`.
- Cada pantalla se suscribe solo a lo que necesita.
- No recargar al cambiar de pestaña si no hubo cambios.
- Alternativa más robusta: streams por repositorio o Riverpod con invalidación
  selectiva.

**Beneficio esperado:** menos consultas, menos rebuilds y mejor respuesta al
navegar.

### 5.2 Consultas independientes ejecutadas en serie (P1)

`ScheduleService.loadDay` y `StatsService.load` hacen varios `await`
secuenciales.

**Recomendación:** usar `Future.wait` para lecturas independientes y medir el
resultado. Mantener escrituras dentro de transacciones.

### 5.3 Catálogos recargados constantemente (P1)

Al cambiar de día se vuelven a leer servicios, manicuristas, clientes y conteos.

**Recomendación:**

- Cachear catálogos en memoria e invalidarlos solo cuando cambian.
- No recalcular conteos de clientes al navegar entre días si no se editó una
  cita o cliente.
- Para catálogos grandes, mover búsqueda/filtro a SQL con `LIMIT`.

### 5.4 Escrituras masivas innecesarias (P1)

- `SqfliteServiceRepository.update` recorre todas las citas aunque solo cambie
  el precio o no cambie el nombre.
- Actualizar cliente/manicurista reescribe todas sus citas aunque los valores
  denormalizados sean iguales.

**Recomendación:**

- Si el nombre del servicio no cambió, no tocar `appointments`.
- Filtrar candidatos antes de decodificar JSON.
- En cliente/manicurista, usar `UPDATE ... WHERE ... AND (campo <> ? OR ...)`.
- No guardar entidades si los valores normalizados no cambiaron.

### 5.5 Guardado al perder foco aunque no haya cambios (P1)

Registro, Clientes, Servicios y Manicuristas pueden escribir en SQLite al
perder foco sin modificaciones reales.

**Recomendación:** dirty tracking por fila y guardado solo cuando cambia el
contenido. Si se mantiene autosave, considerar un pequeño debounce.

### 5.6 Estadísticas recalculadas en cada build (P1)

`StatsController.stats` y `StatsSnapshot.stats` vuelven a recorrer citas.

**Recomendación:** calcular una vez al cambiar el snapshot y almacenar el
`PeriodStats` resultante.

### 5.7 Cálculo de anchos en Clientes (P2)

`ClientsScreen._recalcWidths` ejecuta `TextPainter.layout()` por cada fila.

**Recomendación:** calcular solo sobre los textos más largos, cachear por
contenido o simplificar con anchos flexibles.

### 5.8 Índices y volumen (P2)

Hay índices por fecha, cliente y manicurista. Para históricos grandes puede
ayudar un índice compuesto `(date, time)` y revisar los planes con
`EXPLAIN QUERY PLAN`.

Exportar muchos registros construye todo el CSV en memoria; para volúmenes
grandes conviene escribir por stream.

**Importante:** cualquier índice nuevo debe agregarse con una migración
incremental, sin alterar datos existentes.

---

## 6. Base de datos y backups

### 6.1 Copias del archivo abierto (P0)

El backup diario y el cambio de carpeta copian `diva_nails.db` directamente.
Si hubiera una escritura concurrente, la copia podría quedar inconsistente.

**Recomendación:** usar `VACUUM INTO` para una copia consistente, o cerrar la
conexión antes de copiar. Añadir verificación del archivo resultante.

### 6.2 Migraciones no transaccionales (P1)

La migración de `clients` ejecuta varios DDL/DML por separado. La recuperación
actual ayuda, pero una transacción es más segura.

**Recomendación:** ejecutar cada migración en una transacción y probar
interrupciones antes/después de cada paso.

### 6.3 Backups: retención y restauración

Actualmente hay una copia por día de la semana, junto a la BD.

Mejoras recomendadas:

- Carpeta configurable distinta de la BD.
- Retención adicional semanal/mensual.
- Verificación de integridad (`PRAGMA integrity_check`).
- Flujo guiado de restauración con copia de seguridad previa.
- Aviso visible si falla el backup, no solo `debugPrint`.

### 6.4 Integridad referencial

`PRAGMA foreign_keys = OFF` se mantiene por compatibilidad. No se recomienda
activarlo sin una migración cuidadosa, pero sí:

- Consultas de diagnóstico para huérfanos.
- Tests de invariantes tras borrar/editar.
- Constraints/checks nuevos solo en una migración versionada.

### 6.5 Normalización futura (P2)

`service_ids` y `payment_data` en JSON limitan consultas analíticas y hacen
costosas algunas actualizaciones.

Para escalar, crear `appointment_services` y `appointment_payments` en una
migración que:

1. Cree tablas nuevas.
2. Copie desde JSON.
3. Verifique conteos y totales.
4. Mantenga lectura legacy como fallback durante una versión.
5. No borre los datos antiguos hasta validar la migración.

---

## 7. Dinero y precisión (P2)

Se usa `double` para precios, adicionales, pagos y comisiones. En finanzas puede
acumular errores de redondeo.

**Recomendación:** un value object `Money` basado en centavos para cálculos y
comparaciones. La columna SQLite puede seguir siendo `REAL` por compatibilidad;
la conversión se hace en el mapper.

También centralizar redondeo de comisiones y totales, y documentar si se redondea
por cita, por manicurista o por período.

---

## 8. Seguridad y privacidad

- La BD, backups y CSV contienen datos personales sin cifrar.
- Definir una política mínima de privacidad y acceso a carpetas.
- Evaluar SQLCipher/cifrado de backups si el equipo se comparte.
- No mostrar rutas/excepciones técnicas como mensaje principal al usuario;
  ofrecer detalle aparte.
- Escapar CSV para evitar fórmulas inyectadas.
- Validar rutas de exportación y permisos con errores claros.

---

## 9. UX, accesibilidad y errores

- Sustituir algunos `GestureDetector` por botones con foco, tooltip y semantics.
- Revisar navegación completa por teclado en tablas y diálogos.
- Añadir estados de error con botón **Reintentar** (Caja ya tiene mensaje, pero
  no retry).
- Confirmar restauración de backups y cambios destructivos de ruta.
- Avisar si se cierra/cambia de pestaña con ediciones sin guardar.
- Externalizar textos a localización (`.arb`) si se prevé inglés u otros idiomas.
- Unificar fechas como valores “date-only”; evitar mezclar `DateTime` local y
  UTC en presentación.

---

## 10. Arquitectura y mantenibilidad

- `AppContainer.instance` y `AppData.instance` son prácticos, pero acoplan la UI
  a singletons. Para crecer, inyectar dependencias por constructor o usar
  Provider/Riverpod.
- `PaymentEntry.displayMethod`, `displayNameFor`, `allMethods` y
  `allDisplayNames` pueden unificarse en un solo mapa para evitar duplicación.
- Los shims de `lib/models/` pueden eliminarse cuando ya no haya consumidores.
- Mover rutas de exportación fuera de `ThemeService`; es una responsabilidad de
  infraestructura, no del tema.
- Hacer `ThemeService.load()` tolerante a preferencias corruptas.
- Mantener documentación de decisiones de BD en `ARCHITECTURE.md`.

---

## 11. Pruebas recomendadas

La suite actual es una buena base. Los siguientes añadidos darían más retorno:

1. **Entidades:** `copyWith` con `null`, JSON inválido, fechas inválidas.
2. **CSV:** comillas, `;`, saltos de línea, Unicode y fórmulas.
3. **Widgets:** crear/editar cita, selección de pagos, divisores de columnas,
   errores y reintentos.
4. **Integración:** flujo completo crear cliente → cita → pago → Caja → CSV.
5. **Migraciones:** fixtures de BD reales de versiones antiguas.
6. **Concurrencia:** navegación rápida entre días/semanas.
7. **Rendimiento:** benchmark con 10k/100k citas para carga, edición y export.
8. **Golden tests:** tema claro/oscuro y tablas principales.

Configurar cobertura y una meta razonable por capas, especialmente dominio y
aplicación.

---

## 12. CI/CD y distribución

Recomendado un workflow en `windows-latest` que ejecute:

```bash
flutter pub get
flutter analyze
flutter test --coverage
flutter build windows --release
```

Además:

- Publicar el contenido completo de `build/windows/x64/runner/Release`.
- Crear instalador con MSIX o Inno Setup.
- Firmar el ejecutable/instalador.
- Versionar artefactos con `version` de `pubspec.yaml`.
- Revisar `flutter pub outdated` periódicamente y actualizar con pruebas.
- Añadir comprobación de tests antes de cada release.

---

## 13. Roadmap sugerido

### Corto plazo (1–2 días)

1. Parseo defensivo de entidades.
2. `copyWith` con nullable correcto.
3. Escaping CSV y pruebas.
4. No guardar filas sin cambios.
5. Evitar updates masivos cuando no cambia el nombre/teléfono.
6. Request ID en pantallas con cargas.
7. Memoizar `PeriodStats`.

### Medio plazo (1–2 semanas)

1. Eventos de cambio por entidad y caché de catálogos.
2. `Future.wait` en lecturas paralelas.
3. Backup consistente y verificación.
4. Migraciones transaccionales.
5. Widget/integration tests.
6. CI en Windows y cobertura.
7. `Money` en centavos.

### Largo plazo

1. Normalización de servicios/pagos con migración compatible.
2. Riverpod/Provider e inyección explícita.
3. Localización.
4. Instalador firmado y canal de releases.
5. Restauración de backups y cifrado opcional.

---

## 14. Métricas para validar mejoras

- Tiempo de arranque hasta primera pantalla.
- Latencia p95 al cambiar de día/semana.
- Número de consultas al cambiar de pestaña.
- Tiempo de guardado con 10k y 100k citas.
- Memoria al exportar períodos grandes.
- Tamaño de BD y backups.
- Errores de migración/integridad en instalaciones reales.

---

## 15. Corrección realizada durante esta revisión

Se restauró la actualización automática de **Caja** cuando `AppData` notifica
cambios (por ejemplo, al editar datos y volver a esa pestaña), manteniendo el
mismo comportamiento de refresco que el resto de pantallas.

---

## Conclusión

Diva Nails tiene una base sólida y bien organizada. El siguiente salto de
calidad no requiere reescribir la aplicación: requiere **menos trabajo
innecesario por interacción, lecturas defensivas, exportación robusta y backups
verificables**. Con esos ajustes y CI, el proyecto queda mucho mejor preparado
para uso diario intensivo y crecimiento del histórico.

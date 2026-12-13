# Plan de implementación: gastos e ingresos reales del negocio

> Documento de trabajo para un agente de IA. **Implementado en la versión
> `1.6.3`.** Este documento describe el diseño, los archivos, las reglas de
> negocio, las pruebas y los criterios de aceptación. La versión base de la
> aplicación es `1.5.5+15` y el esquema actual de SQLite es `v6`.

## 1. Objetivo

Agregar dos pestañas nuevas, sin cambiar el comportamiento de las pestañas
actuales:

1. **Gastos**
   - Registrar gastos fijos y variables.
   - Presentar un dashboard con tarjetas, próximos pagos y totales; no una tabla
     editable como las pantallas actuales.
   - Permitir agregar gastos y consultar el historial desde el mismo dashboard.
   - Para gastos fijos, configurar periodicidad semanal, quincenal o mensual y
     los días de pago.
   - Para gastos variables, registrar nombre, descripción, fecha y valor.

2. **Ingresos**
   - Calcular el ingreso neto real del negocio después de:
     - pago calculado a manicuristas;
     - gastos fijos pagados;
     - gastos variables registrados.
   - Seleccionar un mes completo o un rango de fechas personalizado.
   - Exportar un PDF formal, tamaño carta, con los datos del negocio y del
     período, pensado para presentación ante bancos.

La implementación debe mantener arquitectura limpia, modularidad, separación de
responsabilidades, inyección de dependencias, cálculos de dinero en centavos y
una base de datos normalizada.

## 2. Restricciones y decisiones de alcance

### 2.1 Lo que no se debe cambiar

No modificar el comportamiento ni el diseño funcional de estas pantallas:

- Registro (`AppointmentsScreen`).
- Clientes (`ClientsScreen`).
- Servicios (`ServicesScreen`).
- Manicuristas (`ManicuristsScreen`).
- Caja (`StatsScreen`).
- Ajustes (`SettingsScreen`), salvo lo estrictamente necesario para diagnóstico
  o navegación si se agregan nuevas comprobaciones de integridad.

Las pruebas existentes deben seguir pasando sin adaptarlas a un comportamiento
nuevo de esas pantallas.

### 2.2 Lo que sí será necesario tocar de forma aditiva

- `lib/main.dart`: agregar dos destinos al `NavigationBar` y sus dos widgets al
  `IndexedStack`, manteniendo el orden de los existentes.
- `lib/application/app_container.dart`: registrar los nuevos repositorios y
  servicios.
- `lib/services/app_data.dart`: agregar dominios de cambio para gastos y perfil
  del negocio.
- `lib/data/database/database_schema.dart`: agregar la migración `v6 → v7` y las
  nuevas tablas en bases nuevas.
- ARB de español e inglés y sus archivos generados.
- Documentación y versión al finalizar la implementación.

### 2.3 Decisiones funcionales propuestas

1. **Quincenal significa dos pagos al mes**, no “cada 14 días”.
   - Se configurarán dos días del mes; valores predeterminados: `1` y `15`.
   - Ejemplo: nómina los días `15` y `30`.
   - Si se necesitara “cada 14 días”, se dejará para una iteración posterior.

2. **Los gastos fijos tienen definición y pagos separados.**
   - La definición contiene nombre, descripción, valor estimado y calendario.
   - Cada pago real queda registrado por separado, con fecha de pago, fecha de
     vencimiento y valor efectivamente pagado.
   - Esto permite conservar el historial aunque cambie el valor de la definición.

3. **El ingreso neto se calcula con pagos de gastos fijos registrados**, no con
   simples estimaciones de gastos pendientes.
   - Un gasto fijo próximo aparece en el dashboard, pero solo descuenta del
     ingreso cuando se marca como pagado.
   - Los gastos variables descuentan según su fecha de gasto.

4. **Los ingresos por servicios se calculan como en Caja.**
   - Ingreso bruto = suma de `total_price + adicional` de las citas del período.
   - Los adicionales negativos continúan funcionando como descuentos.
   - El pago a manicuristas reutiliza las reglas actuales de `PeriodStats`.
   - El documento debe indicar que las cifras provienen de citas registradas y
     no de extractos bancarios.

5. **Moneda predeterminada: COP.**
   - El perfil del negocio incluirá un código de moneda ISO 4217, inicialmente
     `COP`.
   - Los nuevos importes se almacenarán como enteros en centavos.

6. **Borrado de gastos fijos.**
   - La acción principal será desactivar la definición para conservar el
     historial.
   - Solo se permitirá eliminar definitivamente una definición sin pagos
     asociados.

7. **PDF informativo, no certificación contable.**
   - Debe tener presentación formal, datos del negocio y firmas.
   - Debe incluir una nota metodológica: documento generado desde registros
     internos; no constituye certificación contable ni extracto bancario.

## 3. Arquitectura objetivo

Mantener el flujo actual:

```text
Pantalla / diálogo
        ↓
Controller de presentación
        ↓
Servicio de aplicación
        ↓
Entidad o calculadora de dominio + interfaz de repositorio
        ↓
Implementación SQLite
```

Reglas:

- Los widgets no ejecutan SQL.
- Los widgets no calculan totales financieros.
- Las entidades de dominio no dependen de Flutter ni de SQLite.
- Las fechas de calendario usan el helper `date_only.dart`.
- Los cálculos monetarios usan `Money` y centavos enteros.
- Los servicios se inyectan por constructor, igual que en la arquitectura
  actual.
- La navegación y las notificaciones de cambios usan `AppData`.
- Las pantallas nuevas se integran con `UnsavedChangesGuard`.
- No agregar un framework de estado nuevo.

### 3.1 Estructura propuesta de archivos

```text
lib/
  domain/
    entities/
      fixed_expense.dart
      fixed_expense_payment.dart
      variable_expense.dart
      business_profile.dart
      expense_history_item.dart
      business_finance_report.dart
    repositories/
      expense_repository.dart
      business_profile_repository.dart
    services/
      recurring_expense_schedule.dart
      business_finance_calculator.dart
  data/
    repositories/
      sqflite_expense_repository.dart
      sqflite_business_profile_repository.dart
  application/
    services/
      expense_service.dart
      business_profile_service.dart
      business_finance_service.dart
      business_income_pdf_service.dart
  screens/
    expenses/
      expenses_screen.dart
      expenses_controller.dart
      fixed_expense_dialog.dart
      variable_expense_dialog.dart
      fixed_expense_payment_dialog.dart
      expense_history_view.dart
      expense_dashboard_cards.dart
    income/
      business_income_screen.dart
      business_income_controller.dart
      business_profile_dialog.dart
      business_income_summary.dart
      business_period_picker.dart
```

Ajustar nombres solo si mejora la consistencia con el código existente; no crear
archivos adicionales sin una responsabilidad clara.

## 4. Base de datos: esquema v7

La migración será **aditiva**. No se modificarán las tablas actuales de clientes,
citas, servicios, manicuristas ni pagos de citas.

Todas las tablas nuevas se crearán tanto en `create` para instalaciones nuevas
como en `upgrade` para bases v6. La migración v2 seguirá la cadena:

```text
v2 → v5 → v6 → v7
```

### 4.1 Tabla `fixed_expenses`

Define una obligación recurrente.

| Columna | Tipo | Reglas |
|---|---|---|
| `id` | INTEGER | PK autoincremental |
| `name` | TEXT | Obligatorio, texto recortado |
| `description` | TEXT | Opcional, predeterminado vacío |
| `amount_cents` | INTEGER | Obligatorio, `>= 0` |
| `frequency` | TEXT | `weekly`, `biweekly`, `monthly` |
| `weekly_day` | INTEGER NULL | 1–7, solo semanal |
| `first_pay_day` | INTEGER NULL | 1–31, solo quincenal |
| `second_pay_day` | INTEGER NULL | 1–31, solo quincenal |
| `monthly_day` | INTEGER NULL | 1–31, solo mensual |
| `start_date` | TEXT | Fecha ISO `yyyy-MM-dd` |
| `end_date` | TEXT NULL | Fecha ISO opcional |
| `active` | INTEGER | 0/1, predeterminado 1 |
| `created_at` | TEXT | ISO 8601 UTC |
| `updated_at` | TEXT | ISO 8601 UTC |

Validaciones de coherencia:

- Semanal: `weekly_day` obligatorio y campos de otros ciclos nulos.
- Quincenal: dos días obligatorios, distintos, y demás campos nulos.
- Mensual: `monthly_day` obligatorio y demás campos nulos.
- `end_date`, si existe, no puede ser anterior a `start_date`.

Índice recomendado: `fixed_expenses(active)`.

### 4.2 Tabla `fixed_expense_payments`

Guarda los pagos reales de las definiciones fijas.

| Columna | Tipo | Reglas |
|---|---|---|
| `id` | INTEGER | PK autoincremental |
| `fixed_expense_id` | INTEGER | Referencia a `fixed_expenses.id` |
| `due_date` | TEXT | Ocurrencia programada, ISO `yyyy-MM-dd` |
| `paid_on` | TEXT | Fecha real del pago, ISO `yyyy-MM-dd` |
| `amount_cents` | INTEGER | Valor pagado, `>= 0` |
| `notes` | TEXT | Opcional |
| `created_at` | TEXT | ISO 8601 UTC |

Reglas:

- Restricción única `(fixed_expense_id, due_date)` para impedir que la misma
  ocurrencia se marque como pagada dos veces.
- El valor pagado se guarda como instantánea y no cambia si se edita la
  definición del gasto.
- Índice por `paid_on` para reportes por período.
- Índice único por `(fixed_expense_id, due_date)`.
- La aplicación impedirá borrar una definición con pagos asociados.
- El diagnóstico debe detectar pagos cuya definición ya no exista.

### 4.3 Tabla `variable_expenses`

Guarda gastos puntuales, por ejemplo insumos del spa.

| Columna | Tipo | Reglas |
|---|---|---|
| `id` | INTEGER | PK autoincremental |
| `name` | TEXT | Obligatorio |
| `description` | TEXT | Opcional |
| `amount_cents` | INTEGER | Obligatorio, `>= 0` |
| `spent_on` | TEXT | Fecha ISO `yyyy-MM-dd` |
| `created_at` | TEXT | ISO 8601 UTC |
| `updated_at` | TEXT | ISO 8601 UTC |

Índice recomendado: `variable_expenses(spent_on)`.

### 4.4 Tabla `business_profile`

Perfil único utilizado en el PDF formal.

| Columna | Tipo | Reglas |
|---|---|---|
| `id` | INTEGER | PK con restricción `id = 1` |
| `legal_name` | TEXT | Nombre legal del negocio |
| `tax_id` | TEXT | NIT u otro identificador |
| `representative_name` | TEXT | Representante o titular |
| `representative_id` | TEXT | Documento del representante |
| `address` | TEXT | Dirección |
| `city` | TEXT | Ciudad |
| `phone` | TEXT | Teléfono |
| `email` | TEXT | Correo |
| `currency_code` | TEXT | Predeterminado `COP` |
| `updated_at` | TEXT | ISO 8601 UTC |

Se hará un `upsert` de la fila con `id = 1`.

Campos mínimos para exportar el PDF:

- `legal_name`.
- `tax_id`.
- `representative_name`.

Los demás pueden quedar en blanco y no deben generar filas vacías feas en el
documento.

## 5. Dominio y reglas de cálculo

### 5.1 Calendario de gastos fijos

Crear un servicio puro `RecurringExpenseSchedule`, sin Flutter ni SQLite, con
estas responsabilidades:

- Calcular la próxima ocurrencia desde una fecha.
- Calcular ocurrencias dentro de un rango inclusivo.
- Indicar si una ocurrencia está vencida, próxima o ya pagada.
- Respetar `start_date`, `end_date` y `active`.

Reglas:

- Semanal: mismo día de la semana configurado.
- Quincenal: dos ocurrencias mensuales, en `first_pay_day` y `second_pay_day`.
- Mensual: una ocurrencia mensual en `monthly_day`.
- Si el día no existe en un mes, se usa el último día del mes:
  - día 31 en abril → 30 de abril;
  - día 31 en febrero → 28 o 29, según el año;
  - día 30 en febrero → 28 o 29.
- No almacenar ocurrencias futuras: se calculan de forma determinista.

### 5.2 Historial unificado

`ExpenseHistoryItem` será un modelo de lectura con:

- tipo: fijo o variable;
- id de origen;
- nombre;
- descripción o notas;
- valor en `Money`;
- fecha efectiva;
- fecha de vencimiento, si aplica;
- estado: pagado, pendiente o vencido, si aplica.

El repositorio cargará pagos fijos y gastos variables por rango. El servicio de
aplicación los combinará y ordenará por fecha descendente, sin una consulta por
cada elemento.

### 5.3 Ingreso neto del negocio

Crear `BusinessFinanceCalculator`, puro, que reciba:

- `PeriodStats` o los valores ya calculados por el dominio actual;
- pagos de gastos fijos del período;
- gastos variables del período;
- manicuristas y citas necesarias para los desgloses.

Fórmulas:

```text
ingreso_bruto = ingreso_bruto_actual_de_Caja
pago_manicuristas = manicuristPay_actual_de_Caja
gastos_fijos = Σ pagos_fijos con paid_on dentro del período
gastos_variables = Σ variables con spent_on dentro del período
gastos_totales = gastos_fijos + gastos_variables
ingreso_neto = ingreso_bruto - pago_manicuristas - gastos_totales
margen_neto = ingreso_neto / ingreso_bruto × 100, solo si ingreso_bruto > 0
```

El resultado `BusinessFinanceReport` debe incluir:

- rango `from`/`to`;
- ingreso bruto;
- total recaudado como dato complementario, si se reutiliza `PeriodStats`;
- pago total a manicuristas;
- desglose por manicurista;
- gastos fijos;
- gastos variables;
- gastos totales;
- ingreso neto;
- margen neto opcional;
- número de citas;
- número de citas sin manicurista asignada;
- desgloses de gastos para el PDF.

Si hay citas sin manicurista asignada, el dashboard y el PDF mostrarán una nota
para evitar interpretar el neto como una cifra de nómina completa.

## 6. Servicios de aplicación

### 6.1 `ExpenseService`

Responsabilidades:

- CRUD de gastos variables.
- CRUD y desactivación de gastos fijos.
- Registrar y eliminar pagos de ocurrencias fijas.
- Cargar el dashboard:
  - total fijo pagado en el período;
  - total variable del período;
  - gasto total;
  - próximos vencimientos;
  - gastos vencidos no pagados;
  - historial reciente.
- Consultar historial con filtros por tipo, texto y rango.
- Notificar cambios mediante `DataDomain.expenses`.

No debe construir widgets ni mostrar `SnackBar`.

### 6.2 `BusinessProfileService`

Responsabilidades:

- Cargar el perfil.
- Validar campos requeridos.
- Validar formato básico de correo cuando no esté vacío.
- Guardar el perfil.
- Notificar `DataDomain.businessProfile`.

### 6.3 `BusinessFinanceService`

Responsabilidades:

- Cargar una sola vez los datos del período.
- Reutilizar `StatsService` para citas y manicuristas.
- Consultar gastos mediante el repositorio de gastos.
- Invocar `BusinessFinanceCalculator`.
- Invalidar o recargar cuando cambien citas, manicuristas o gastos.

### 6.4 `BusinessIncomePdfService`

Separar generación y escritura:

- Un builder recibe el reporte, el perfil, el período y las etiquetas
  localizadas, y devuelve bytes PDF.
- Un writer guarda los bytes en el directorio configurado.
- La pantalla coordina permisos/validaciones y muestra el resultado.

Esto permite probar el PDF sin abrir ventanas ni depender del sistema de
archivos en la mayoría de las pruebas.

## 7. Interfaz de usuario

### 7.1 Navegación

Orden propuesto:

1. Registro.
2. Clientes.
3. Servicios.
4. Manicuristas.
5. Caja.
6. **Gastos**.
7. **Ingresos**.
8. Ajustes.

Ajustes permanece al final. Actualizar el límite de índice de navegación de 5 a
7. Las rutas de corrección existentes deben seguir apuntando a los mismos
índices.

Etiquetas cortas: `Gastos` / `Expenses` e `Ingresos` / `Income`. Verificar que
la barra no se desborde en el ancho mínimo soportado por la app.

### 7.2 Pestaña Gastos

Usar tarjetas y listas, no una tabla editable.

Secciones:

1. Selector de período, con mes actual por defecto.
2. Tarjetas de resumen:
   - fijos pagados;
   - variables;
   - total;
   - próximos pagos.
3. Acciones principales:
   - **Agregar gasto fijo**.
   - **Agregar gasto variable**.
   - **Ver historial**.
4. Próximos vencimientos:
   - nombre, fecha, valor y estado;
   - acción **Marcar como pagado**;
   - acción editar definición;
   - acción desactivar.
5. Historial reciente con acceso al historial completo.

Formulario de gasto fijo:

- nombre obligatorio;
- descripción opcional;
- valor mayor o igual a cero;
- periodicidad;
- campos de días condicionados por la periodicidad;
- fecha de inicio;
- fecha final opcional;
- activo/inactivo.

Formulario de gasto variable:

- nombre obligatorio;
- descripción opcional;
- valor mayor o igual a cero;
- fecha del gasto, hoy por defecto.

Formulario para marcar pago fijo:

- ocurrencia seleccionada;
- fecha real de pago;
- valor sugerido desde la definición, editable;
- notas opcionales.

Historial:

- filtros por tipo, rango y texto;
- lista de tarjetas agrupadas por fecha;
- estados vacíos y de error con reintento;
- edición/eliminación de variables;
- eliminación de un pago fijo con confirmación;
- sin tabla.

### 7.3 Pestaña Ingresos

Similar en interacción a Caja, pero sin alterar Caja.

Contenido:

1. Selector de modo:
   - mes completo;
   - rango personalizado.
2. Selector de mes/año o fechas desde/hasta.
3. Tarjetas:
   - ingreso bruto;
   - pago a manicuristas;
   - gastos fijos;
   - gastos variables;
   - ingreso neto;
   - margen neto, cuando sea calculable.
4. Desglose de gastos y de manicuristas.
5. Nota si hay citas sin manicurista.
6. Acciones:
   - **Datos del negocio**.
   - **Exportar PDF**.

Al exportar:

- Validar los datos mínimos del negocio.
- Si faltan, abrir el formulario y continuar solo después de guardar.
- Generar el PDF en el directorio de `ExportSettingsService`.
- Mostrar mensaje localizado con la ruta resultante.
- Manejar errores mediante `ErrorHandler`.

## 8. PDF formal tamaño carta

### 8.1 Dependencia

Agregar el paquete `pdf` a `pubspec.yaml`.

No agregar `printing` en el MVP: el requisito es exportar el archivo, no abrir
una vista previa. Se puede evaluar después.

### 8.2 Formato

- `PdfPageFormat.letter`.
- Márgenes uniformes aproximados de 40–48 puntos.
- `MultiPage` para soportar historiales largos.
- Encabezado y pie de página coherentes en todas las páginas.
- Fuentes legibles y verificación manual de tildes, `ñ` y símbolo de moneda.
- Si las fuentes incorporadas no cubren los caracteres necesarios, agregar una
  fuente TTF libre con su licencia, no copiar fuentes sin licencia.

### 8.3 Contenido

1. Encabezado:
   - nombre legal;
   - NIT;
   - dirección, ciudad, teléfono y correo disponibles;
   - representante.
2. Título: **Estado de ingresos del negocio**.
3. Período y fecha de generación.
4. Resumen financiero:
   - ingreso bruto;
   - pago a manicuristas;
   - gastos fijos;
   - gastos variables;
   - gastos totales;
   - ingreso neto;
   - margen neto.
5. Desglose por manicurista.
6. Desglose de gastos fijos pagados.
7. Desglose de gastos variables.
8. Notas:
   - metodología de cálculo;
   - citas sin manicurista, si existen;
   - documento basado en registros internos y no certificación contable.
9. Espacios para firma del representante y, opcionalmente, contador.
10. Pie con numeración `Página X de Y` y fecha de generación.

El PDF sí puede usar tablas formales para los desgloses. La restricción de “no
tabla” aplica al dashboard de gastos.

### 8.4 Nombre de archivo

Formato propuesto, seguro para Windows:

```text
DivaNails_Ingresos_YYYY-MM-DD_a_YYYY-MM-DD_YYYYMMDD_HHmmss.pdf
```

## 9. Localización

Agregar claves ARB en español e inglés para:

- pestañas;
- dashboard;
- formularios;
- periodicidades y días;
- estados de gastos;
- historial;
- validaciones;
- ingreso neto y desgloses;
- datos del negocio;
- etiquetas y notas del PDF;
- errores de exportación.

Seguir el patrón actual del CSV: construir un objeto de etiquetas desde
`AppLocalizations` en la pantalla y pasarlo al generador del PDF, para que el
servicio no dependa de `BuildContext`.

No dejar cadenas españolas visibles sin su equivalente inglés.

## 10. Integridad, backups y privacidad

- Agregar al diagnóstico la detección de pagos fijos huérfanos.
- Agregar detección de definiciones con campos de periodicidad incoherentes.
- No reintroducir advertencias sobre adicionales negativos.
- Los backups completos incluirán automáticamente las nuevas tablas.
- Verificar restauración de una BD con gastos.
- Actualizar `PRIVACY.md`: los PDF con información financiera se guardan
  localmente en la carpeta de exportación y no se envían a servidores.

## 11. Plan de pruebas

### 11.1 Dominio

Pruebas exhaustivas de calendario:

- semanal en cada día de la semana;
- quincenal días 1/15 y 15/30;
- mensual día 31 en meses de 30 días;
- febrero en año bisiesto y no bisiesto;
- inicio/fin dentro y fuera del rango;
- gasto inactivo;
- rangos inclusivos;
- ocurrencia ya pagada;
- duplicado de pago.

Pruebas financieras:

- período sin citas ni gastos;
- solo gastos;
- adicional negativo;
- ingreso bruto cero y margen nulo;
- neto negativo;
- citas sin manicurista;
- valores en centavos sin errores de punto flotante;
- límites exactos `from` y `to`.

### 11.2 Repositorios

- CRUD de fijos y variables.
- Reapertura de BD conservando datos.
- Filtros por fecha.
- Orden del historial.
- Prevención de pagos duplicados.
- Bloqueo de borrado de definición con historial.
- Consultas agregadas sin N+1.

### 11.3 Migraciones

Obligatorio probar:

1. BD nueva directamente en v7.
2. v6 → v7, conservando datos actuales.
3. v2 → v7 sintética.
4. **La BD real importante**, siempre sobre una copia:

```text
C:\Users\josea\Downloads\diva_nails.db
```

Resultados de referencia verificados previamente para esa BD:

| Métrica | Valor esperado |
|---|---:|
| Versión original | 2 |
| Clientes | 209 |
| Citas | 571 |
| Servicios | 55 |
| Manicuristas | 2 |
| Servicios de citas | 683 |
| Pagos de citas | 609 |
| Suma `total_price` | 35.543.000 |
| Suma `adicional` | 3.093.000 |

Después de migrar a v7:

- `PRAGMA user_version = 7`.
- `PRAGMA integrity_check = ok`.
- Conteos y sumas anteriores sin cambios.
- `service_ids` y `payment_data` ausentes.
- Sin triggers antiguos de adicional no negativo.
- Nuevas tablas e índices presentes y vacíos.
- Adicional negativo todavía permitido.
- Archivo original sin modificar.

Repetir la prueba sobre una copia de la BD local actual para validar v6 → v7.

### 11.4 Widgets

- Dashboard con estado vacío.
- Crear gasto fijo y variable.
- Validaciones de formularios.
- Cambio de periodicidad y campos visibles.
- Marcar ocurrencia como pagada.
- Filtros del historial.
- Cambio mes/rango en Ingresos.
- Exportación bloqueada si falta perfil.
- Integración con `UnsavedChangesGuard`.
- Etiquetas en español e inglés.

### 11.5 PDF

- Bytes con encabezado PDF válido.
- Tamaño carta.
- Período y perfil incluidos.
- Totales coherentes con el reporte.
- Caso sin gastos.
- Caso con muchos gastos y varias páginas.
- Tildes y `ñ`.
- Nombre de archivo válido.
- Revisión visual manual obligatoria antes del release.

Mantener el umbral de cobertura de CI y aumentarlo solo si la nueva suite lo
soporta de manera estable; no prometer 100 % de cobertura de UI.

## 12. Fases de implementación

### Fase 0 — Preparación

- Crear rama de trabajo.
- Ejecutar análisis y suite base.
- Conservar copias de las BD reales.
- Confirmar la interpretación de quincenal propuesta en este plan.

**Salida:** base estable y datos de referencia documentados.

### Fase 1 — Esquema v7 y persistencia

- Crear tablas e índices.
- Crear entidades e interfaces.
- Implementar repositorios SQLite.
- Conectar migraciones y pruebas de persistencia.

**Criterio de salida:** migraciones v2/v6 → v7 y CRUD de repositorios pasan.

### Fase 2 — Reglas de dominio

- Implementar calendario recurrente.
- Implementar calculadora financiera.
- Completar pruebas de borde.

**Criterio de salida:** todos los cálculos se prueban sin Flutter ni SQLite.

### Fase 3 — Servicios e inyección

- Crear servicios de gastos, perfil, finanzas y PDF.
- Registrar dependencias en `AppContainer`.
- Agregar dominios de cambio en `AppData`.

**Criterio de salida:** servicios integrados y pruebas con repositorios falsos.

### Fase 4 — Pestaña Gastos

- Dashboard, formularios, pagos e historial.
- Integración con guardia de cambios y localización.

**Criterio de salida:** flujo completo de gastos funcional sin alterar las demás
pestañas.

### Fase 5 — Pestaña Ingresos

- Selector de período.
- Resumen y desgloses.
- Perfil del negocio.

**Criterio de salida:** el neto coincide con pruebas de dominio y se actualiza al
cambiar citas o gastos.

### Fase 6 — PDF

- Builder, writer, formulario previo y exportación.
- Pruebas de bytes y revisión visual.

**Criterio de salida:** PDF carta formal, legible y con cifras correctas.

### Fase 7 — Verificación y entrega

- `dart format`.
- `flutter analyze --no-fatal-infos`.
- Suite completa y benchmarks por separado.
- Cobertura.
- Pruebas de las BD reales sobre copias.
- Build de Windows release.
- Actualizar `ARCHITECTURE.md`, `APP_REVIEW.md`, `README.md`, `README.es.md` y
  `PRIVACY.md`.
- Incrementar versión a una nueva minor, previsiblemente `1.6.3`.
- Commit, push, tag y release con instalador y portable ZIP.

## 13. Criterios finales de aceptación

- [x] Existen dos pestañas nuevas y las seis actuales conservan su
      comportamiento.
- [x] Se pueden crear, editar, desactivar y consultar gastos fijos.
- [x] Se pueden crear, editar, eliminar y filtrar gastos variables.
- [x] El dashboard muestra próximos vencimientos y permite registrar pagos.
- [x] El historial combina gastos fijos pagados y variables.
- [x] Ingresos permite mes o rango personalizado.
- [x] El neto descuenta manicuristas, fijos pagados y variables.
- [x] El PDF es tamaño carta, formal, multipágina y con datos del negocio.
- [x] La BD importante migra a v7 sin pérdida ni alteración de cifras.
- [x] Español e inglés están cubiertos.
- [x] Análisis, pruebas, cobertura mínima y build de Windows pasan.
- [x] Documentación y release quedan actualizados.

## 14. Fuera de alcance del MVP

- Conciliación bancaria.
- Cuentas por pagar de gastos variables.
- Nómina con fechas reales de pago a manicuristas.
- Adjuntar recibos o imágenes.
- Presupuestos y proyecciones.
- Envío del PDF por correo o a servicios externos.
- Firma digital con validez legal.
- Frecuencia “cada 14 días”, distinta de quincenal dos veces al mes.

## 15. Iteración 1.7.0 — certificación, XLSX y dashboard

Implementada sobre la base de la iteración 1.6.3:

- La vista de Ingresos se convierte en un dashboard responsive con tarjetas KPI,
  gráfico facturado vs. recaudado, dona de distribución, ranking de remuneración
  del personal, resumen compacto y barra de recaudo.
- Se elimina el desglose extenso de gastos de la vista de Ingresos; el detalle se
  conserva en el XLSX y en el historial de Gastos.
- La vista de Gastos incorpora gráficos de tendencia y composición, vencidos y
  total por pagar, manteniendo próximos pagos e historial ordenados por fecha.
- El PDF se rediseña como certificación formal para bancos en Colombia: membrete,
  NIT, destinatario, período, ingresos/egresos, valor en letras y firmas. Se
  eliminan las citas y las citas sin manicurista del documento.
- “Pago a manicuristas” pasa a “Remuneración del personal”.
- Se agrega exportación XLSX detallada con hojas de resumen, ingresos, gastos y
  personal, ordenada por fecha.
- El shell usa barra lateral en pantallas anchas y navegación inferior en
  pantallas angostas. El contenido se limita a un ancho máximo para evitar
  líneas y tarjetas demasiado largas en monitores horizontales.
- Se agregan etiquetas en español e inglés para todos los elementos nuevos.

## 16. Iteración 1.7.1 — navegación, título y ajustes

- Se agrega `NavigationSettingsService` para elegir la posición de la
  navegación (inferior o lateral), persistida en `SharedPreferences`.
- El valor por defecto es inferior. La posición elegida se usa siempre, sin
  importar el ancho de la ventana.
- La barra de título nativa de Windows adopta el color de tema seleccionado
  mediante DWM; en Windows 10 se aplica el modo oscuro como respaldo.
- Ajustes se reorganiza en cuatro secciones responsive: Apariencia, Datos y
  almacenamiento, Mantenimiento e Información.
- Se agregan pruebas para la persistencia de la posición de navegación y las
  nuevas etiquetas en español e inglés.

## 17. Iteración 1.7.2 — caja, registro y errores (rama develop)

- Se corrige el registro de citas en días sin datos: el repositorio devuelve una
  lista mutable y la pantalla copia la lista del día antes de agregar la primera
  cita. Esto elimina la excepción `Unsupported operation` y el estado falso de
  "cambios sin guardar" al seleccionar un cliente.
- Se agrega `AppLogger` para persistir errores de UI, `FlutterError.onError` y
  `PlatformDispatcher.onError` en `logs/errors.log`, con acceso desde
  Ajustes > Mantenimiento.
- La pantalla de Caja se renueva como dashboard responsive: KPI, reparto del
  ingreso, avance de cobros, medios de pago, detalle por manicurista y
  exportación. Incluye un botón para volver al período actual.
- Se agregan pruebas de regresión para la primera cita del día, el logger, el
  dashboard de Caja y sus controles en ancho angosto.
- El selector de período de Caja ahora forma parte del scroll junto con el
  dashboard, y se eliminan los botones del AppBar en Caja e Ingresos.
- "Abrir registro" crea la carpeta y el archivo de log antes de abrir Explorer.
- En Ajustes, la etiqueta "Exportar Excel" pasa a "Ubicación para exportar".
- Manicuristas incorpora buscador y fila de alta rápida, con encabezados y
  dimensiones alineadas con Clientes y Servicios.
- Se amplía la suite con pruebas de selección de servicios/manicuristas, alta y
  borrado en los catálogos, diálogos de gastos, diagnósticos de Ajustes,
  navegación de Caja e historial de citas. La cobertura sube a ~82.5% y el
  cálculo excluye los getters generados de localización.

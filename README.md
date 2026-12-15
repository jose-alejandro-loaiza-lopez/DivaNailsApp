# Diva Nails

[**English**](README.md) | [Español](README.es.md)

> Desktop management for a nail spa: appointments, clients, services, cash reports, expenses and business income.

[![Flutter](https://img.shields.io/badge/Flutter-Desktop-02569B?logo=flutter&logoColor=white)](https://flutter.dev/desktop)
[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows)

## Overview

Diva Nails is a Flutter desktop application for Windows that centralizes the daily operation of a nail spa. It manages appointments, clients, services, manicurists, cash reports, recurring and variable expenses, and formal business income statements, with local persistence and a configurable visual theme.

Current version: **1.7.2+23**.

## Features

- Appointment schedule with time, client, services and payment status.
- CRUD for clients, services and manicurists with search.
- Cash dashboard with weekly or date-range periods, KPI cards, revenue split, collection progress, payment-method breakdown and manicurist detail.
- Dashboard-style expense and income screens with KPI cards, charts and a responsive desktop layout.
- Expense dashboard with recurring fixed expenses, variable expenses with unit price and number of units (total = unit price × units), upcoming payments and full history, showing the most recent payments first.
- Business income dashboard with billed, collected, receivable, personnel compensation, expenses and net income.
- Formal letter-size income certification for Colombian banks: business letterhead, NIT, period, amounts in words, representative and accountant signature blocks.
- Detailed XLSX export with summary, income, expenses and personnel sheets.
- Export reports to Excel and back up the local database.
- Safe backup verification and guided restore from a `.db` file.
- Persistent error log for UI, platform and backup/restore failures, accessible from Settings > Maintenance, plus retry views for load errors.
- Database integrity diagnostics and versioned validation triggers.
- Unsaved-changes protection when switching tabs or closing the app.
- Spanish/English localization for the main navigation shell and the new dashboards.
- Business validation for payments, birthdays, profit percentages and additional charges, including negative discounts.
- Light and dark themes with a configurable accent color.
- Configurable navigation position (bottom or side), persisted in Settings and applied regardless of window width.
- Optional PIN protection for the Cash, Expenses and Income tabs, configurable from Settings > Security; once entered, the PIN stays unlocked until the app is closed.
- Native Windows title bar tinted with the selected theme color (Windows 11; dark-mode fallback on Windows 10).
- Reorganized Settings with Appearance, Security, Data and storage, Maintenance, and Information sections.
- Smooth animated mouse-wheel scrolling across lists, tables and dialogs.
- Local SQLite storage for offline operation.

## Tech Stack

- Flutter Desktop
- Dart
- SQLite (`sqflite_common_ffi`)
- SharedPreferences
- FilePicker
- `pdf` for formal PDF reports
- `archive` for the XLSX writer

## Architecture

- `lib/domain/`: entities and pure business rules.
- `lib/application/`: use cases and application services.
- `lib/data/`: SQLite repositories and database migrations.
- `lib/screens/`: feature screens and controllers.
- `lib/widgets/`: reusable widgets, including the dashboard charts and smooth scroll.
- `lib/l10n/`: Spanish and English ARB files.

See [ARCHITECTURE.md](ARCHITECTURE.md) for the full design and schema. Release
notes live in [GitHub Releases](https://github.com/jose-alejandro-loaiza-lopez/DivaNailsApp/releases).

## Tests

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
flutter analyze
```

The automated suite currently contains **204 tests** plus **2 benchmark tests**.
Coverage is checked in CI with a 70% minimum.

## Build

```powershell
flutter pub get
flutter build windows --release
```

### Installer

A tag like `v1.7.2` triggers the Windows workflow to build a portable ZIP and an
Inno Setup installer. Signing runs automatically when the certificate secrets
are configured.

```powershell
# Local installer build (Inno Setup required)
iscc /DMyAppVersion=1.7.2 installer\diva_nails.iss
```

## Author

Diva Nails desktop application.

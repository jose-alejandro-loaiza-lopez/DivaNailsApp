# Diva Nails

[**English**](README.md) | [Español](README.es.md)

> Desktop management for a nail spa: appointments, clients, services, cash reports, expenses and business income.

[![Flutter](https://img.shields.io/badge/Flutter-Desktop-02569B?logo=flutter&logoColor=white)](https://flutter.dev/desktop)
[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows)

## Overview

Diva Nails is a Flutter desktop application for Windows that centralizes the daily operation of a nail spa. It manages appointments, clients, services, manicurists, cash reports, recurring and variable expenses, and formal business income statements, with local persistence and a configurable visual theme.

Current version: **1.6.4+20**.

## Features

- Appointment schedule with time, client, services and payment status.
- CRUD for clients, services and manicurists with search.
- Weekly and date-range cash reports.
- Expense dashboard with recurring fixed expenses, variable expenses, upcoming payments and full history.
- Business income tab with net income after manicurist payments and expenses.
- Formal letter-size PDF income statement for bank presentations.
- Export reports to Excel and back up the local database.
- Safe backup verification and guided restore from a `.db` file.
- Failure log for backup/restore problems and retry views for load errors.
- Database integrity diagnostics and versioned validation triggers.
- Unsaved-changes protection when switching tabs or closing the app.
- Spanish/English localization for the main navigation shell.
- Business validation for payments, birthdays, profit percentages and additional charges, including negative discounts.
- Light and dark themes with a configurable accent color.
- Smooth animated mouse-wheel scrolling across lists, tables and dialogs.
- Local SQLite storage for offline operation.

## Tech Stack

- Flutter Desktop
- Dart
- SQLite (`sqflite_common_ffi`)
- SharedPreferences
- FilePicker
- PDF generation (`pdf`)

## Architecture

The project is split into `domain`, `application`, `data` and presentation
layers, using the Repository pattern and dependency injection. See
[ARCHITECTURE.md](ARCHITECTURE.md) for details and the database compatibility
strategy.

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md): layers, patterns and database compatibility.
- [APP_REVIEW.md](APP_REVIEW.md): technical review, priorities and improvement roadmap.
- [PRIVACY.md](PRIVACY.md): local data storage and privacy policy.

## Getting Started

### Requirements

- Flutter 3.x with Windows desktop support enabled
- Visual Studio with the Desktop development with C++ workload

### Installation and run

```bash
flutter pub get
flutter run -d windows
```

### Tests and release build

```bash
flutter test
flutter analyze
flutter build windows --release
```

The automated suite currently contains **167 tests** plus **2 benchmark tests**.
Databases from previous versions are migrated automatically. A v2 database is
fully rebuilt into the normalized current schema (v6) and the legacy JSON
columns are removed; no manual export/import is required.

```bash
flutter test --exclude-tags benchmark
flutter test --tags benchmark
```

### Installer

A tag like `v1.6.4` triggers the Windows workflow to build a portable ZIP and an
Inno Setup installer. Signing runs automatically when the certificate secrets
are configured.

```powershell
# Local installer build (Inno Setup required)
iscc /DMyAppVersion=1.6.4 installer\diva_nails.iss
```

## Author

**José Alejandro Loaiza López**

- GitHub: [@jose-alejandro-loaiza-lopez](https://github.com/jose-alejandro-loaiza-lopez)
- University: Universidad Central del Valle del Cauca (UCEVA)

## License

This project is shared for academic and portfolio purposes. No license file is currently included.

# Diva Nails

[**English**](README.md) | [Español](README.es.md)

> Desktop management for a nail spa: appointments, clients, services and cash reports.

[![Flutter](https://img.shields.io/badge/Flutter-Desktop-02569B?logo=flutter&logoColor=white)](https://flutter.dev/desktop)
[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows)

## Overview

Diva Nails is a Flutter desktop application for Windows that centralizes the daily operation of a nail spa. It manages appointments, clients, services, manicurists and cash reports, with local persistence and a configurable visual theme.

## Features

- Appointment schedule with time, client, services and payment status.
- CRUD for clients, services and manicurists with search.
- Weekly and date-range cash reports.
- Export reports to Excel and back up the local database.
- Light and dark themes with a configurable accent color.
- Local SQLite storage for offline operation.

## Tech Stack

- Flutter Desktop
- Dart
- SQLite (`sqflite_common_ffi`)
- SharedPreferences
- FilePicker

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
flutter build windows
```

## Author

**José Alejandro Loaiza López**

- GitHub: [@jose-alejandro-loaiza-lopez](https://github.com/jose-alejandro-loaiza-lopez)
- University: Universidad Central del Valle del Cauca (UCEVA)

## License

This project is shared for academic and portfolio purposes. No license file is currently included.

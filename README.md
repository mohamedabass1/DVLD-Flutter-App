# DVLD App

Flutter client for the Driving Vehicle License Department (DVLD) system.

## Architecture

The application uses a feature-based structure with shared infrastructure:

```text
lib/
├── app/                 # App bootstrap, environment and routing
├── core/                # Networking, errors, theme, utilities and widgets
├── shared/              # Cross-feature enums and shared types
└── features/            # Feature modules
    ├── auth/
    ├── users/
    ├── dashboard/
    ├── countries/
    ├── license_classes/
    ├── people/
    ├── applications/
    ├── drivers/
    └── licenses/
```

Each feature follows the same broad separation of concerns:

- `application/` — Riverpod providers and application state.
- `data/` — DTOs and API repositories.
- `presentation/` — screens and feature-specific widgets.

## Requirements

- Flutter with Dart SDK `>=3.3.0 <4.0.0`
- A running DVLD API instance

## Configuration

The API base URL is supplied through `--dart-define` rather than stored as a secret in source code.

Examples:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:5040/
```

For an Android emulator, the project defaults to `http://10.0.2.2:5040/`.

For a physical device, pass the API host's LAN address explicitly:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:5040/
```

Do not commit production credentials, private keys, API secrets, or local environment files.

## Install and run

```bash
flutter pub get
flutter run
```

Before committing changes locally, it is recommended to run:

```bash
flutter analyze
flutter test
```

> The current source archive does not contain a `test/` suite yet, so `flutter test` is currently a future quality step rather than an existing test suite.

## Repository workflow

The repository is organized around a protected `main` branch, an integration `develop` branch, and feature branches for meaningful application areas. Feature branches are merged into `develop`; release branches are merged into `main` after final verification.

## Security

The repository's `.gitignore` excludes Flutter build output, generated files, IDE metadata, local configuration, signing keys and other machine-specific artifacts. API endpoints are configurable through Dart environment defines.

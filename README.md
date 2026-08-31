# DVLD Management System

A modern **Flutter-based administrative application** for managing
driving- and vehicle-related licensing workflows. The project is
organized around feature-based modules, shared UI components,
centralized networking, and Riverpod state management.

> **Project status:** Active development\
> **Primary language:** Dart\
> **Framework:** Flutter\
> **Architecture:** Feature-based / layered architecture\
> **UI direction:** Arabic RTL with English locale support

------------------------------------------------------------------------

## Overview

**DVLD** is an administrative management system designed around common
licensing-office workflows. The application provides a structured
interface for authentication, dashboards, people, drivers, countries,
license classes, licenses, applications, and users.

The codebase is intentionally organized so that each business feature
owns its data, state, and presentation layers while reusable
infrastructure remains inside `core` and shared definitions remain
inside `shared`.

### Main capabilities

-   🔐 User authentication and session restoration
-   📊 Administrative dashboard and statistics
-   👤 People management
-   🚗 Driver management
-   🌍 Countries management
-   🪪 License classes management
-   🪪 Driving-license management
-   📝 License/application management
-   👥 User management
-   🔑 Password-change workflow
-   🌐 REST API communication
-   ⚠️ Centralized API error handling
-   🔎 Network request logging during development
-   🌐 Arabic RTL interface with English locale support
-   📱 Responsive, reusable UI components

------------------------------------------------------------------------

## Architecture

The project follows a **feature-first architecture** with clear
separation between presentation, application state, and data access.

``` text
lib/
├── app/
│   ├── app.dart
│   ├── env.dart
│   └── router.dart
│
├── core/
│   ├── error/
│   ├── network/
│   │   └── interceptors/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── applications/
│   ├── auth/
│   ├── countries/
│   ├── dashboard/
│   ├── drivers/
│   ├── license_classes/
│   ├── licenses/
│   ├── people/
│   └── users/
│
├── shared/
│   └── enums/
│
└── main.dart
```

### Layer responsibilities

  -----------------------------------------------------------------------
  Layer                               Responsibility
  ----------------------------------- -----------------------------------
  `presentation`                      Screens and reusable
                                      feature-specific widgets

  `application`                       Riverpod providers, state, and
                                      feature orchestration

  `data`                              DTOs, repositories, and API-facing
                                      data access

  `core`                              Shared infrastructure such as
                                      networking, errors, theme,
                                      utilities, and widgets

  `shared`                            Cross-feature enums and common
                                      definitions

  `app`                               Application bootstrap, routing, and
                                      environment configuration
  -----------------------------------------------------------------------

This structure keeps business features isolated and makes the
application easier to maintain and extend.

------------------------------------------------------------------------

## Tech Stack

The source currently uses the following Flutter/Dart technologies:

-   **Flutter**
-   **Dart**
-   **Riverpod** / `flutter_riverpod` --- state management
-   **Dio** --- HTTP client and API communication
-   **GoRouter** --- application navigation
-   **Flutter Localizations** --- localization and RTL support

The exact package versions are defined by the complete Flutter project's
`pubspec.yaml`.

------------------------------------------------------------------------

## Feature Modules

### Authentication

Located in:

``` text
lib/features/auth/
```

Includes:

-   Splash screen
-   Login screen
-   Session restoration
-   Login/logout state
-   Authentication repository
-   Login response DTO
-   Riverpod authentication provider

### Dashboard

Located in:

``` text
lib/features/dashboard/
```

Provides:

-   Dashboard screen
-   Statistics
-   Dashboard repository
-   Dashboard DTO
-   State management

### People

Located in:

``` text
lib/features/people/
```

Provides:

-   People list
-   Person details
-   Person creation/editing form
-   Person cards
-   Person DTOs
-   Repository and provider layers

### Drivers

Located in:

``` text
lib/features/drivers/
```

Provides:

-   Drivers list
-   Driver details
-   Driver data access
-   Driver state management

### Licenses

Located in:

``` text
lib/features/licenses/
```

Provides:

-   License list
-   License details
-   License issuing workflow
-   License cards
-   License DTOs
-   Repository and provider layers

### License Classes

Located in:

``` text
lib/features/license_classes/
```

Provides management of available license classes and their associated
data.

### Applications

Located in:

``` text
lib/features/applications/
```

Provides:

-   Application list
-   Application details
-   Application creation
-   Application cards
-   Application state management

### Countries

Located in:

``` text
lib/features/countries/
```

Provides country data used throughout the application.

### Users

Located in:

``` text
lib/features/users/
```

Provides:

-   Users list
-   User details
-   User creation/editing
-   Password change
-   User DTOs
-   User repository/provider

------------------------------------------------------------------------

## Networking

Network communication is centralized through:

``` text
lib/core/network/dio_client.dart
```

The application uses a shared `Dio` instance with dedicated interceptors
for:

``` text
Logging
   ↓
Authentication
   ↓
Error handling
```

This keeps API communication consistent across feature modules.

### API base URL

The API URL is configured through Dart's `--dart-define` mechanism
rather than being hardcoded into feature code.

Example:

``` bash
flutter run --dart-define=API_BASE_URL=http://localhost:5040/
```

For an Android emulator:

``` bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5040/
```

For a physical device on the same local network:

``` bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:5040/
```

Replace the address with the actual API server address.

### Network logging

Verbose network logging is enabled during development and automatically
disabled for release builds.

------------------------------------------------------------------------

## Localization & RTL

The application is primarily designed for Arabic users.

The current application configuration includes:

-   Arabic locale
-   English locale
-   Flutter material localization
-   RTL layout
-   Accessibility-aware text scaling

The application starts with:

``` text
Locale: ar
Direction: RTL
```

------------------------------------------------------------------------

## Getting Started

### Prerequisites

Install:

1.  Flutter SDK
2.  Dart SDK (included with Flutter)
3.  Android Studio and/or Xcode depending on the target platform
4.  A running DVLD API/backend

Verify Flutter:

``` bash
flutter doctor
```

### Installation

Clone the repository:

``` bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
cd YOUR_REPOSITORY
```

Install dependencies:

``` bash
flutter pub get
```

Configure the API endpoint:

``` bash
flutter run --dart-define=API_BASE_URL=http://localhost:5040/
```

Then run the application normally:

``` bash
flutter run
```

> **Important:** The supplied source archive for this repository
> contains the `lib/` application source. A complete runnable Flutter
> repository should also include the standard Flutter project files such
> as `pubspec.yaml` and platform directories.

------------------------------------------------------------------------

## Development Workflow

The repository is organized to support feature-based Git development.

Recommended workflow:

``` text
main
  │
  └── develop
       ├── feature/core
       ├── feature/auth
       ├── feature/dashboard
       ├── feature/people
       ├── feature/drivers
       ├── feature/license-classes
       ├── feature/licenses
       ├── feature/applications
       └── feature/users
```

### Branch conventions

Use:

``` text
feature/<feature-name>
fix/<issue-name>
refactor/<area>
docs/<topic>
release/<version>
```

Examples:

``` bash
feature/auth
feature/users
fix/login-validation
refactor/network-layer
docs/readme
release/v1.0.0
```

### Commit conventions

Use clear, action-oriented commit messages.

Examples:

``` text
feat: add authentication flow
feat: implement people management
feat: add license issuing workflow
fix: handle invalid API responses
refactor: organize shared widgets
docs: update project documentation
```

------------------------------------------------------------------------

## Code Quality

Before opening a pull request, run:

``` bash
flutter analyze
```

Format the project:

``` bash
dart format .
```

Run tests when available:

``` bash
flutter test
```

A typical validation sequence is:

``` bash
flutter pub get
dart format .
flutter analyze
flutter test
```

------------------------------------------------------------------------

## Project Structure Guidelines

When adding a new business feature, follow the existing structure:

``` text
features/
└── new_feature/
    ├── application/
    │   └── providers/
    ├── data/
    │   ├── models/
    │   └── repository/
    └── presentation/
        ├── screens/
        └── widgets/
```

### Recommended rules

-   Keep API/data access inside `data`.
-   Keep state management inside `application`.
-   Keep screens and feature-specific widgets inside `presentation`.
-   Put reusable infrastructure in `core`.
-   Avoid duplicating shared widgets across features.
-   Keep environment-specific configuration outside business logic.
-   Prefer small, focused providers and repositories.
-   Reuse common error handling and network infrastructure.

------------------------------------------------------------------------

## Security Notes

-   Do not commit API secrets, passwords, tokens, or private keys.
-   Configure environment-specific API URLs through `--dart-define`.
-   Keep production credentials outside source control.
-   Review logging configuration before production releases.
-   Do not expose sensitive authentication data in debug logs.

------------------------------------------------------------------------

## Roadmap

Potential future improvements:

-   [ ] Add comprehensive unit tests
-   [ ] Add widget and integration tests
-   [ ] Add automated CI/CD
-   [ ] Add production environment configuration
-   [ ] Improve localization coverage
-   [ ] Add role-based access control
-   [ ] Add offline/error recovery strategies
-   [ ] Add automated code-quality checks
-   [ ] Add release build documentation

------------------------------------------------------------------------

## Contributing

Contributions are welcome.

1.  Create a feature branch.
2.  Make focused changes.
3.  Format the code.
4.  Run analysis and tests.
5.  Write a clear commit message.
6.  Open a pull request against `develop`.

Example:

``` bash
git checkout develop
git pull origin develop

git checkout -b feature/new-feature

# Make your changes

dart format .
flutter analyze
flutter test

git add .
git commit -m "feat: add new feature"
git push -u origin feature/new-feature
```

------------------------------------------------------------------------

## License

Add the project's license information here.

If this project is private or intended for internal use, replace this
section with the appropriate ownership and usage terms.

------------------------------------------------------------------------

## Author

**DVLD Management System**

Built with Flutter and Dart.

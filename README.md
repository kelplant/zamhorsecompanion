# Zambia Horse Companion

Official ZANEF (Zambia National Equestrian Federation) mobile companion app for riders in Zambia.

## Features

- **Dressage Test Viewer**: Visual representation of dressage tests with movement-by-movement progression
- **Eventing Tests**: British Eventing dressage tests for cross-country events
- **Multi-language Support**: English, French, German, Spanish, Portuguese, Bemba, Chinyanja

## Getting Started

### Prerequisites

- Flutter SDK 3.2.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / Xcode for platform builds

### Installation

```bash
# Install dependencies
flutter pub get

# Generate localization files
flutter gen-l10n

# Run the app
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # App configuration
├── core/
│   ├── l10n/                 # Localization (7 languages)
│   ├── theme/                # App theming
│   └── router/               # Navigation (go_router)
├── features/
│   ├── home/                 # Main menu
│   ├── dressage_test/        # Dressage module
│   │   ├── data/models/      # Data models
│   │   └── presentation/     # Screens & widgets
│   └── settings/             # App settings
└── shared/                   # Shared widgets
```

## Supported Languages

| Code | Language    | Flag |
|------|-------------|------|
| en   | English     | GB   |
| fr   | Francais    | FR   |
| de   | Deutsch     | DE   |
| es   | Espanol     | ES   |
| pt   | Portugues   | PT   |
| bem  | Ichibemba   | ZM   |
| ny   | Chinyanja   | ZM   |

## Navigation

```
Main Menu
├── Tests
│   ├── Dressage
│   │   └── [Test Viewer]
│   └── Eventing
│       └── [Test Viewer]
└── Settings
    └── Language Selection
```

## Tests Data

Dressage tests are stored as JSON files in `assets/tests/`:
- USDF (United States Dressage Federation) tests
- British Eventing tests

## License

Copyright ZANEF - All rights reserved.

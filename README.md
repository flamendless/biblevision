# NOTE

THIS IS A PROJECT ALMOST COMPLETELY WRITTEN BY FREE LLM MODEL.
THIS IS A TEST TO SEE HOW FAR I CAN BUILD A PROJECT BY JUST PROMPTING.

---

# Bible Vision

A fully offline mobile application that captures or uploads an image, extracts Bible verse references using on-device OCR, and retrieves verse content from a local SQLite database.

## Features

- **OCR Text Recognition** - Extract text from images using on-device ML Kit
- **Reference Parsing** - Detect Bible verse references (e.g., "John 3:16", "Ps 23:1")
- **Offline Support** - All processing happens locally, no internet required
- **Multiple Translations** - Support for various Bible translations

## Prerequisites

- Flutter SDK 3.0+
- Android SDK (for Android builds)
- Xcode (for iOS builds)
- Git

## macOS Setup

```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Flutter
brew install flutter

# Verify Flutter installation
flutter doctor
```

See `ANDROID.md`

## Clone & Setup

```bash
git clone <repository-url>
cd bible_vision

# Install Flutter dependencies
flutter pub get
```

## Run the App

```bash
# Run on connected device/emulator
flutter run
```

## Project Structure

```
lib/
├── core/                    # Reusable utilities
│   ├── book_abbreviations.dart
│   ├── reference_parser.dart
│   └── text_normalizer.dart
├── data/                    # Data layer
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/                  # Business logic
│   ├── entities/
│   ├── repositories/
│   └── use_cases/
└── main.dart
```

## Database

The app uses SQLite for local storage. The database schema is defined in `database_schema.sql`.

## Testing

```bash
# Run unit tests
flutter test
```

## Architecture

This app follows **Clean Architecture** with 4 layers:

1. **Presentation** - UI, widgets, state management
2. **Domain** - Business logic, entities, use cases (no framework dependencies)
3. **Data** - Repository implementations, datasources
4. **Core** - Shared utilities, regex patterns, mappings

See `architecture.md` for detailed architecture documentation.

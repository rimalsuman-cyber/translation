# PolyTranslate AI

PolyTranslate AI is a premium Flutter translation app for text, speech,
conversation, OCR, history, favorites, and voice playback workflows.

The project follows Clean Architecture with MVVM and Riverpod. Feature code is
split across screens, providers, repositories, services, models, database, theme,
widgets, and core utilities as documented in `PROJECT.md`.

## Features

- Google Cloud Translation API integration with automatic language detection.
- Paragraph translation with structured responses and retry handling.
- Local Hive translation cache to reduce API calls and support repeated offline
  translations.
- Speech-to-text with continuous listening, pause, resume, stop, locale
  selection, and detected-language feedback.
- Text-to-speech with system voices, voice selection, speed, pitch, volume,
  auto play, replay, stop, and offline voice checks where supported.
- OCR from camera or gallery with crop support, multilingual recognition,
  highlighted blocks, and translation of extracted text.
- Conversation mode with split-screen speakers, continuous microphone,
  automatic translation, and automatic speech playback.
- History and favorites with search, delete, import, export, sort, filter,
  recent translations, and pinned favorites.
- Settings for default languages, theme preference, voice, speech speed,
  auto speak, auto copy, font size, notifications, privacy, backup, restore,
  and cache management.
- Material 3 dark premium UI with glass panels, gradients, Lottie hooks,
  shimmer placeholders, animated cards, animated buttons, Hero transitions,
  and responsive layouts.

## Project Structure

```text
lib/
  core/             Shared config, routing, errors, constants
  database/         Hive-backed persistence and cache services
  models/           Immutable feature models
  providers/        Riverpod view models and dependency providers
  repositories/     Data access and feature coordination
  screens/          App screens
  services/         External APIs and platform SDK wrappers
  theme/            Material 3 theme and color tokens
  utils/            Logging and general utilities
  widgets/          Reusable UI primitives
assets/
  lottie/           Local animation assets
```

## Quick Start

```bash
flutter pub get
flutter run --dart-define=GOOGLE_TRANSLATE_API_KEY=<your-google-cloud-key>
```

Flutter/Dart were not available in the current review environment, so analyzer
and runtime verification still need to be run on a machine with Flutter latest
stable installed.

## Guides

- `PROJECT.md` - architecture and coding standards
- `INSTALLATION.md` - local setup and platform permissions
- `DEPLOYMENT.md` - build and release guidance
- `TESTING.md` - manual and automated test plan
- `FUTURE_IMPROVEMENTS.md` - roadmap ideas

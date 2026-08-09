# PolyTranslate AI Project Guide

## Purpose

PolyTranslate AI is a premium AI translation app for text, speech, and live conversation experiences across Android, iOS, Windows, macOS, and Web.

The current implementation includes the Flutter foundation, premium UI,
LibreTranslate-compatible free translation, optional Google Cloud Translation
integration, speech recognition, text-to-speech, OCR, conversation mode, local
history/favorites, settings, caching, and optimization infrastructure.

## Architecture

The app follows Clean Architecture with MVVM:

- `screens/`: View layer. Screens compose widgets and subscribe to view models.
- `widgets/`: Reusable UI components with no business logic.
- `providers/`: Riverpod providers and view models.
- `models/`: Immutable data models and enums.
- `repositories/`: Interfaces and repository implementations that coordinate data sources.
- `services/`: Platform, network, AI, speech, and text-to-speech service boundaries.
- `core/`: Shared app constants, failures, routing, and base abstractions.
- `theme/`: Material 3 theme, color tokens, typography, and visual effects.
- `utils/`: Formatting, validation, debouncing, and general helpers.
- `localization/`: Localization setup and generated localization assets.
- `database/`: Local persistence contracts and data stores.
- `assets/`: Images, sounds, fonts, animations, and other bundled resources.

## Coding Standards

- Prefer small, focused files with one primary class per file.
- Keep business logic out of widgets.
- Use Riverpod providers for dependency injection and state ownership.
- View models expose UI state and intent methods.
- Repositories hide service and persistence details from view models.
- Services wrap platform APIs, external SDKs, and remote APIs.
- Use immutable state objects.
- Keep user-facing strings ready for localization.
- Document public abstractions and non-obvious decisions.
- Add tests near features as behavior is introduced.

## Theme Direction

The design system uses a dark premium palette:

- Background: `#0B0B0B`
- Primary: `#6D28D9`
- Secondary: `#FF7A00`
- Accent Green: `#22C55E`
- Accent Red: `#EF4444`
- Cards: `#1A1A1A`

Visual language:

- Material 3
- Rounded corners
- Glassmorphism surfaces
- Smooth gradients
- Subtle motion
- Responsive layouts

## Setup

Install Flutter latest stable, then run:

```bash
flutter pub get
flutter run
```

The default translation provider is LibreTranslate-compatible. Run without a
key, or point to a self-hosted/free endpoint:

```bash
flutter run --dart-define=LIBRE_TRANSLATE_BASE_URL=http://localhost:5000
```

For Google Cloud Translation, explicitly select the provider and pass the API
key at build or run time instead of committing secrets:

```bash
flutter run --dart-define=TRANSLATION_PROVIDER=google --dart-define=GOOGLE_TRANSLATE_API_KEY=<your-google-cloud-key>
```

Speech recognition uses the `speech_to_text` plugin. When platform folders are
generated, add microphone and speech permissions:

- Android: `RECORD_AUDIO`, `INTERNET`, and speech recognition service queries.
- iOS/macOS: `NSSpeechRecognitionUsageDescription` and
  `NSMicrophoneUsageDescription`.

Text-to-speech uses the `flutter_tts` plugin for system voices, voice selection,
rate, pitch, volume, stop, replay, and offline voice checks where the platform
supports them. Android platform folders should use `minSdkVersion 21` or higher
and declare `android.intent.action.TTS_SERVICE` in manifest queries for Android
11+.

OCR uses `image_picker`, `image_cropper`, and
`google_mlkit_text_recognition`. ML Kit OCR is available on Android and iOS.
When platform folders are generated:

- Add camera and photo library permissions for image capture/selection.
- Android: use `minSdkVersion 21` or higher and add `UCropActivity` for image
  cropping.
- For Chinese, Devanagari, Japanese, and Korean OCR, add the matching native ML
  Kit language packages listed by `google_mlkit_text_recognition`.

History and favorites use Hive through `hive_flutter`. Translation records are
stored as JSON-style maps to avoid generated adapters at this stage. Import and
export use JSON files through `file_picker`.

Settings are persisted in Hive as JSON-style maps. Settings own user defaults
such as default languages, theme preference, voice preference, speech speed,
auto speak/copy, font size, notifications, privacy mode, backup/restore, and
cache management.

The premium UI layer uses shared animation primitives for performance:
route-level page transitions, Hero continuity, small local Lottie assets,
shimmer loading placeholders, animated press states, animated card entrances,
and glass surfaces wrapped in repaint boundaries.

Optimization standards:

- Hive is initialized lazily on first persistence access to reduce startup work.
- Translation requests pass through a local Hive cache before calling the active
  translation provider.
- Identical in-flight translation requests are de-duplicated.
- Cached translations provide limited offline support for repeated requests.
- API keys must be injected with `--dart-define`; never commit secrets or log
  full key values.
- Logging and error reporting should use `AppLogger` and `ErrorReporter` so
  production telemetry can be connected later without scattering print calls.
- Cache management should clear translation cache separately from history data.

When adding generated files or native platform folders, use:

```bash
flutter create --platforms=android,ios,windows,macos,web .
```

Run this from the repository root after Flutter is installed.

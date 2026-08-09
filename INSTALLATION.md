# Installation Guide

## Requirements

- Flutter latest stable
- Dart SDK bundled with Flutter
- Android Studio or Xcode for mobile platform builds
- Visual Studio with Desktop development workload for Windows builds
- Optional DeepL API Free key
- Optional Google Cloud project with Cloud Translation API enabled

## Setup

```bash
flutter pub get
flutter create --platforms=android,ios,windows,macos,web .
```

Run the app with the default MyMemory provider:

```bash
flutter run
```

Public free translation instances may be slow, unavailable, or rate-limited. For
a more reliable free setup, run LibreTranslate yourself and point the app to it:

```bash
flutter run --dart-define=LIBRE_TRANSLATE_BASE_URL=http://localhost:5000
```

If you later choose Google Cloud Translation, select the Google provider and
pass your key:

```bash
flutter run --dart-define=TRANSLATION_PROVIDER=google --dart-define=GOOGLE_TRANSLATE_API_KEY=<your-google-cloud-key>
```

To use DeepL Free, select the DeepL provider and pass your DeepL key:

```bash
flutter run --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<your-deepl-key>
```

Do not commit API keys. Keep keys in shell profiles, CI secrets, or secure
platform-specific secret storage.

## Platform Permissions

Android:

- `INTERNET`
- `RECORD_AUDIO`
- `CAMERA`
- photo/media access for gallery selection
- speech recognition and TTS service queries for Android 11+
- `minSdkVersion 21` or higher for OCR, crop, and TTS support

iOS and macOS:

- `NSMicrophoneUsageDescription`
- `NSSpeechRecognitionUsageDescription`
- `NSCameraUsageDescription`
- `NSPhotoLibraryUsageDescription`

OCR uses ML Kit on Android and iOS. Add native ML Kit language packages for
Chinese, Devanagari, Japanese, or Korean recognition when those scripts are
needed.

## Local Data

History, favorites, settings, and translation cache are stored locally with Hive.
The app initializes Hive lazily so startup remains fast.

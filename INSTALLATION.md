# Installation Guide

## Requirements

- Flutter latest stable
- Dart SDK bundled with Flutter
- Android Studio or Xcode for mobile platform builds
- Visual Studio with Desktop development workload for Windows builds
- Google Cloud project with Cloud Translation API enabled

## Setup

```bash
flutter pub get
flutter create --platforms=android,ios,windows,macos,web .
```

Run the app with a Google Translation key:

```bash
flutter run --dart-define=GOOGLE_TRANSLATE_API_KEY=<your-google-cloud-key>
```

Do not commit API keys. Keep local keys in shell profiles, CI secrets, or secure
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

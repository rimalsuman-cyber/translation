# Deployment Guide

## Build Inputs

All release builds must receive the translation API key through `--dart-define`:

```bash
flutter build <target> --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Use CI secrets or local environment variables to inject the value. Never hardcode
the key in Dart, native manifests, or generated files.

## Web

```bash
flutter build web --release --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Host the `build/web` output on a static host. Configure HTTPS and cache static
assets aggressively, but avoid exposing private keys in public repositories.

## Android

```bash
flutter build appbundle --release --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Before release, verify Android permissions, ML Kit packages, app signing,
Play Store privacy declarations, and microphone/camera data disclosures.

## iOS

```bash
flutter build ipa --release --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Before App Store submission, verify Info.plist permission copy, speech
recognition entitlement behavior, camera/photo usage, and privacy nutrition
labels.

## Desktop

```bash
flutter build windows --release --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
flutter build macos --release --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Verify speech, TTS, file picker, and local Hive storage paths on each desktop
target. Some OCR features are mobile-only because ML Kit text recognition is
available on Android and iOS.

## Release Checklist

- Run `flutter analyze`.
- Run automated tests.
- Complete manual feature verification from `TESTING.md`.
- Confirm API key is injected securely and not logged.
- Confirm cache clearing, export, and import work on the target platform.
- Confirm privacy copy matches enabled platform permissions.

# Deployment Guide

## Build Inputs

The app defaults to MyMemory for no-key testing. For local web preview, use the
provided local proxy:

```bash
flutter build web --release --dart-define=MYMEMORY_BASE_URL=http://127.0.0.1:8080/api/mymemory
```

To use DeepL Free:

```bash
flutter build <target> --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
```

To use a self-hosted LibreTranslate-compatible provider:

```bash
flutter build <target> --dart-define=TRANSLATION_PROVIDER=libre --dart-define=LIBRE_TRANSLATE_BASE_URL=<url>
```

To use Google Cloud Translation instead:

```bash
flutter build <target> --dart-define=TRANSLATION_PROVIDER=google --dart-define=GOOGLE_TRANSLATE_API_KEY=<secret>
```

Use CI secrets or local environment variables to inject secret values. Never
hardcode keys in Dart, native manifests, or generated files.

## Web

```bash
flutter build web --release --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
```

Host the `build/web` output on a static host. Configure HTTPS and cache static
assets aggressively, but avoid exposing private keys in public repositories.

## Android

```bash
flutter build appbundle --release --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
```

Before release, verify Android permissions, ML Kit packages, app signing,
Play Store privacy declarations, and microphone/camera data disclosures.

## iOS

```bash
flutter build ipa --release --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
```

Before App Store submission, verify Info.plist permission copy, speech
recognition entitlement behavior, camera/photo usage, and privacy nutrition
labels.

## Desktop

```bash
flutter build windows --release --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
flutter build macos --release --dart-define=TRANSLATION_PROVIDER=deepl --dart-define=DEEPL_API_KEY=<secret>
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

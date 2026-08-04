# Testing Guide

## Static Checks

```bash
flutter pub get
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

Run these before every release and after dependency upgrades.

## Manual Smoke Test

1. Start the app and verify the splash screen routes to Home.
2. Open every Home tile and confirm back navigation returns cleanly.
3. Resize web or desktop windows across narrow, tablet, and wide widths.
4. Confirm Settings loads without blocking startup.

## Translation

- Translate short text with source set to auto.
- Translate multi-paragraph text and verify paragraph order is preserved.
- Swap languages and translate again.
- Submit empty input and confirm no API request is attempted.
- Disable network after translating once and verify cached repeated translation
  can be reused.
- Confirm loading and error states are visible.

## Speech Recognition

- Load available locales.
- Start continuous listening.
- Pause, resume, and stop.
- Select a manual locale and confirm recognition still updates Translate input.
- Clear microphone permissions and verify a readable error appears.

## Text To Speech

- Load system voices.
- Select a voice when supported.
- Adjust speed, pitch, and volume.
- Speak, stop, replay, and enable auto play after translation.
- Verify offline voice status where the platform exposes it.

## OCR

- Pick from camera.
- Pick from gallery.
- Crop the selected image.
- Extract text.
- Verify recognized blocks are highlighted.
- Translate extracted text.
- Send extracted text to the Translate screen.

## Conversation

- Select Person A and Person B languages.
- Start Person A microphone and complete a turn.
- Verify translation is added to the correct panel.
- Verify translated speech plays automatically.
- Swap languages, clear the conversation, and stop listening.

## History, Favorites, And Settings

- Save a recent translation.
- Favorite and pin a record.
- Search, sort, filter, delete, export, and import records.
- Change default languages, voice, speech speed, auto speak, auto copy, font
  size, notifications, privacy mode, and cache settings.
- Restart the app and confirm persisted settings are restored.

## Performance Checks

- Confirm startup does not eagerly open Hive boxes.
- Confirm repeated identical translation requests are de-duplicated.
- Confirm cached translations do not call Google again.
- Watch rebuild-heavy screens while typing, listening, and speaking.
- Verify large OCR images do not cause visible memory pressure.

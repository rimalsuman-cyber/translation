# Future Improvements

- Add automated unit tests for repositories, cache keys, settings persistence,
  import/export, and view model state transitions.
- Add widget tests for navigation, responsive breakpoints, translation panels,
  OCR controls, conversation panels, and settings sections.
- Add integration tests on Android and iOS for microphone, TTS, camera, gallery,
  and OCR permission flows.
- Add a production telemetry adapter behind `ErrorReporter`.
- Add secure native key retrieval or backend token exchange for production
  deployments that need stricter key protection.
- Add streaming translation once the chosen backend supports it.
- Add glossary, phrasebook, and domain-specific terminology controls.
- Add fully localized app strings and generated localization files.
- Add offline translation packs through a supported on-device model when
  available.
- Add account sync for history, favorites, settings, and backups.
- Add accessibility audits for screen readers, dynamic type, keyboard
  navigation, and high contrast.
- Add desktop-specific OCR alternatives because ML Kit OCR is Android/iOS
  focused.

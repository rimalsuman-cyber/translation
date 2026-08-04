import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/settings_database_service.dart';
import '../models/app_settings.dart';
import '../models/language.dart';
import '../repositories/settings_repository.dart';
import 'home_view_model.dart';
import 'text_to_speech_providers.dart';
import 'translation_memory_providers.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(SettingsDatabaseService());
});

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsState>((ref) {
  return SettingsViewModel(
    ref.watch(settingsRepositoryProvider),
    ref.read(homeViewModelProvider.notifier),
    ref.read(textToSpeechViewModelProvider.notifier),
    ref.read(translationMemoryViewModelProvider.notifier),
  )..load();
});

class SettingsViewModel extends StateNotifier<SettingsState> {
  SettingsViewModel(
    this._repository,
    this._homeViewModel,
    this._ttsViewModel,
    this._memoryViewModel,
  ) : super(SettingsState(settings: AppSettings.defaults()));

  final SettingsRepository _repository;
  final HomeViewModel _homeViewModel;
  final TextToSpeechViewModel _ttsViewModel;
  final TranslationMemoryViewModel _memoryViewModel;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, message: null);
    try {
      final settings = await _repository.load();
      _homeViewModel.setSourceLanguage(settings.defaultSourceLanguage);
      _homeViewModel.setTargetLanguage(settings.defaultTargetLanguage);
      _ttsViewModel.updateSpeed(settings.speechSpeed);
      _ttsViewModel.toggleAutoPlay(settings.autoSpeak);
      if (settings.voiceId != null) {
        _ttsViewModel.selectVoice(settings.voiceId);
      }
      state = state.copyWith(isLoading: false, settings: settings);
    } catch (error) {
      state = state.copyWith(isLoading: false, message: error.toString());
    }
  }

  Future<void> updateSourceLanguage(Language language) {
    _homeViewModel.setSourceLanguage(language);
    return _save(
      state.settings.copyWith(defaultSourceLanguage: language),
    );
  }

  Future<void> updateTargetLanguage(Language language) {
    _homeViewModel.setTargetLanguage(language);
    return _save(
      state.settings.copyWith(defaultTargetLanguage: language),
    );
  }

  Future<void> updateThemeMode(AppThemeMode mode) {
    return _save(state.settings.copyWith(themeMode: mode));
  }

  Future<void> updateVoice(String? voiceId) {
    _ttsViewModel.selectVoice(voiceId);
    return _save(
      state.settings.copyWith(
        voiceId: voiceId,
        clearVoice: voiceId == null,
      ),
    );
  }

  Future<void> updateSpeechSpeed(double value) {
    _ttsViewModel.updateSpeed(value);
    return _save(state.settings.copyWith(speechSpeed: value));
  }

  Future<void> updateAutoSpeak(bool value) {
    _ttsViewModel.toggleAutoPlay(value);
    return _save(state.settings.copyWith(autoSpeak: value));
  }

  Future<void> updateAutoCopy(bool value) {
    return _save(state.settings.copyWith(autoCopy: value));
  }

  Future<void> updateFontSize(double value) {
    return _save(state.settings.copyWith(fontSize: value));
  }

  Future<void> updateNotifications(bool value) {
    return _save(state.settings.copyWith(notificationsEnabled: value));
  }

  Future<void> updatePrivacyMode(bool value) {
    return _save(state.settings.copyWith(privacyMode: value));
  }

  Future<void> backup() async {
    await _memoryViewModel.exportJson();
    state = state.copyWith(message: 'Backup exported');
  }

  Future<void> restore() async {
    await _memoryViewModel.importJson();
    state = state.copyWith(message: 'Restore complete');
  }

  Future<void> clearCache() async {
    await _memoryViewModel.clearCache();
    state = state.copyWith(message: 'Cache cleared');
  }

  Future<void> _save(AppSettings settings) async {
    state = state.copyWith(settings: settings, message: null);
    await _repository.save(settings);
  }
}

class SettingsState {
  const SettingsState({
    required this.settings,
    this.isLoading = false,
    this.message,
  });

  final AppSettings settings;
  final bool isLoading;
  final String? message;

  SettingsState copyWith({
    AppSettings? settings,
    bool? isLoading,
    String? message,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }
}

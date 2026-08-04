import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/speech_recognition_locale.dart';
import '../repositories/translation_repository.dart';
import '../services/device_speech_service.dart';
import '../services/speech_service.dart';
import 'translation_providers.dart';

final speechServiceProvider = Provider<SpeechService>((ref) {
  final service = DeviceSpeechService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final speechViewModelProvider =
    StateNotifierProvider<SpeechViewModel, SpeechViewState>((ref) {
  return SpeechViewModel(
    ref.watch(speechServiceProvider),
    ref.watch(translationRepositoryProvider),
    ref.read(translateViewModelProvider.notifier),
  );
});

class SpeechViewModel extends StateNotifier<SpeechViewState> {
  SpeechViewModel(
    this._speechService,
    this._translationRepository,
    this._translateViewModel,
  )
      : super(const SpeechViewState());

  final SpeechService _speechService;
  final TranslationRepository _translationRepository;
  final TranslateViewModel _translateViewModel;
  Timer? _restartTimer;

  Future<void> loadLocales() async {
    if (state.locales.isNotEmpty || state.isLoadingLocales) {
      return;
    }
    state = state.copyWith(isLoadingLocales: true, errorMessage: null);
    try {
      final locales = await _speechService.availableLocales();
      state = state.copyWith(isLoadingLocales: false, locales: locales);
    } catch (error) {
      state = state.copyWith(
        isLoadingLocales: false,
        errorMessage: error.toString(),
      );
    }
  }

  void selectLocale(String? localeId) {
    state = state.copyWith(selectedLocaleId: localeId, errorMessage: null);
  }

  Future<void> start() async {
    _restartTimer?.cancel();
    state = state.copyWith(
      isListening: true,
      isPaused: false,
      isContinuous: true,
      errorMessage: null,
    );
    await _startSession();
  }

  Future<void> pause() async {
    _restartTimer?.cancel();
    await _speechService.pauseListening();
    state = state.copyWith(isListening: false, isPaused: true);
  }

  Future<void> resume() async {
    state = state.copyWith(isListening: true, isPaused: false, errorMessage: null);
    await _speechService.resumeListening(
      onResult: _handleResult,
      onError: _handleError,
      onStatus: _handleStatus,
      localeId: state.selectedLocaleId,
    );
  }

  Future<void> stop() async {
    _restartTimer?.cancel();
    await _speechService.stopListening();
    state = state.copyWith(isListening: false, isPaused: false, isContinuous: false);
  }

  Future<void> _startSession() async {
    try {
      await _speechService.startListening(
        onResult: _handleResult,
        onError: _handleError,
        onStatus: _handleStatus,
        localeId: state.selectedLocaleId,
      );
    } catch (error) {
      state = state.copyWith(
        isListening: false,
        isPaused: false,
        errorMessage: error.toString(),
      );
    }
  }

  void _handleResult(String recognizedText, bool isFinal) {
    state = state.copyWith(
      recognizedText: recognizedText,
      isFinalResult: isFinal,
      errorMessage: null,
    );
    _translateViewModel.updateInput(recognizedText);
    if (isFinal && state.selectedLocaleId == null) {
      _detectSpokenLanguage(recognizedText);
    }
  }

  Future<void> _detectSpokenLanguage(String recognizedText) async {
    try {
      final detection = await _translationRepository.detectLanguage(
        text: recognizedText,
      );
      state = state.copyWith(
        detectedLanguageCode: detection.languageCode,
        errorMessage: null,
      );
    } catch (_) {
      state = state.copyWith(detectedLanguageCode: null);
    }
  }

  void _handleError(String error) {
    state = state.copyWith(
      isListening: false,
      errorMessage: error,
    );
  }

  void _handleStatus(String status) {
    state = state.copyWith(status: status);
    if (!state.isContinuous || state.isPaused) {
      return;
    }
    if (status == 'done' || status == 'notListening') {
      _restartTimer?.cancel();
      _restartTimer = Timer(const Duration(milliseconds: 350), _startSession);
    }
  }

  @override
  void dispose() {
    _restartTimer?.cancel();
    _speechService.stopListening();
    super.dispose();
  }
}

class SpeechViewState {
  const SpeechViewState({
    this.locales = const [],
    this.selectedLocaleId,
    this.recognizedText = '',
    this.status = 'idle',
    this.isListening = false,
    this.isPaused = false,
    this.isContinuous = false,
    this.isLoadingLocales = false,
    this.isFinalResult = false,
    this.detectedLanguageCode,
    this.errorMessage,
  });

  final List<SpeechRecognitionLocale> locales;
  final String? selectedLocaleId;
  final String recognizedText;
  final String status;
  final bool isListening;
  final bool isPaused;
  final bool isContinuous;
  final bool isLoadingLocales;
  final bool isFinalResult;
  final String? detectedLanguageCode;
  final String? errorMessage;

  SpeechViewState copyWith({
    List<SpeechRecognitionLocale>? locales,
    String? selectedLocaleId,
    String? recognizedText,
    String? status,
    bool? isListening,
    bool? isPaused,
    bool? isContinuous,
    bool? isLoadingLocales,
    bool? isFinalResult,
    String? detectedLanguageCode,
    String? errorMessage,
  }) {
    return SpeechViewState(
      locales: locales ?? this.locales,
      selectedLocaleId: selectedLocaleId ?? this.selectedLocaleId,
      recognizedText: recognizedText ?? this.recognizedText,
      status: status ?? this.status,
      isListening: isListening ?? this.isListening,
      isPaused: isPaused ?? this.isPaused,
      isContinuous: isContinuous ?? this.isContinuous,
      isLoadingLocales: isLoadingLocales ?? this.isLoadingLocales,
      isFinalResult: isFinalResult ?? this.isFinalResult,
      detectedLanguageCode: detectedLanguageCode ?? this.detectedLanguageCode,
      errorMessage: errorMessage,
    );
  }
}

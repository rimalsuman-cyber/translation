import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/conversation_turn.dart';
import '../models/language.dart';
import '../repositories/translation_repository.dart';
import '../services/speech_service.dart';
import '../services/text_to_speech_service.dart';
import 'speech_providers.dart';
import 'text_to_speech_providers.dart';
import 'translation_providers.dart';

final conversationViewModelProvider =
    StateNotifierProvider<ConversationViewModel, ConversationViewState>((ref) {
  return ConversationViewModel(
    ref.watch(speechServiceProvider),
    ref.watch(translationRepositoryProvider),
    ref.watch(textToSpeechServiceProvider),
  );
});

class ConversationViewModel extends StateNotifier<ConversationViewState> {
  ConversationViewModel(
    this._speechService,
    this._translationRepository,
    this._textToSpeechService,
  ) : super(ConversationViewState.initial());

  final SpeechService _speechService;
  final TranslationRepository _translationRepository;
  final TextToSpeechService _textToSpeechService;
  Timer? _restartTimer;
  bool _isHandlingTurn = false;

  void selectPersonALanguage(Language language) {
    state = state.copyWith(personALanguage: language, errorMessage: null);
  }

  void selectPersonBLanguage(Language language) {
    state = state.copyWith(personBLanguage: language, errorMessage: null);
  }

  void swapLanguages() {
    state = state.copyWith(
      personALanguage: state.personBLanguage,
      personBLanguage: state.personALanguage,
      errorMessage: null,
    );
  }

  Future<void> startFor(ConversationSpeaker speaker) async {
    _restartTimer?.cancel();
    await _textToSpeechService.stop();
    state = state.copyWith(
      activeSpeaker: speaker,
      isListening: true,
      isTranslating: false,
      liveTranscript: '',
      errorMessage: null,
    );
    await _startSession();
  }

  Future<void> stop() async {
    _restartTimer?.cancel();
    _isHandlingTurn = false;
    await _speechService.stopListening();
    await _textToSpeechService.stop();
    state = state.copyWith(
      activeSpeaker: null,
      isListening: false,
      isTranslating: false,
      liveTranscript: '',
      clearActiveSpeaker: true,
    );
  }

  void clearConversation() {
    state = state.copyWith(turns: const [], liveTranscript: '', errorMessage: null);
  }

  Future<void> _startSession() async {
    final activeSpeaker = state.activeSpeaker;
    if (activeSpeaker == null) {
      return;
    }

    try {
      await _speechService.startListening(
        onResult: _handleSpeechResult,
        onError: _handleError,
        onStatus: _handleStatus,
        localeId: _sourceLanguageFor(activeSpeaker).code,
      );
    } catch (error) {
      state = state.copyWith(
        isListening: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> _handleSpeechResult(String text, bool isFinal) async {
    state = state.copyWith(liveTranscript: text, errorMessage: null);
    if (!isFinal || text.trim().isEmpty || state.activeSpeaker == null) {
      return;
    }

    final speaker = state.activeSpeaker!;
    final sourceLanguage = _sourceLanguageFor(speaker);
    final targetLanguage = _targetLanguageFor(speaker);

    _isHandlingTurn = true;
    state = state.copyWith(isTranslating: true);
    try {
      final response = await _translationRepository.translateText(
        text: text,
        sourceLanguageCode: sourceLanguage.code,
        targetLanguageCode: targetLanguage.code,
      );
      final translatedText = response.translatedText;
      final turn = ConversationTurn(
        speaker: speaker,
        sourceLanguageCode: sourceLanguage.code,
        targetLanguageCode: targetLanguage.code,
        originalText: text,
        translatedText: translatedText,
      );
      state = state.copyWith(
        isTranslating: false,
        liveTranscript: '',
        turns: [...state.turns, turn],
      );
      await _textToSpeechService.speak(
        text: translatedText,
        languageCode: targetLanguage.code,
        speed: 0.5,
        pitch: 1,
        volume: 1,
      );
      _isHandlingTurn = false;
      if (state.activeSpeaker != null && state.isListening) {
        _restartTimer?.cancel();
        _restartTimer = Timer(const Duration(milliseconds: 350), _startSession);
      }
    } catch (error) {
      _isHandlingTurn = false;
      state = state.copyWith(
        isTranslating: false,
        errorMessage: error.toString(),
      );
    }
  }

  void _handleError(String error) {
    state = state.copyWith(isListening: false, errorMessage: error);
  }

  void _handleStatus(String status) {
    state = state.copyWith(status: status);
    if (!state.isListening || state.activeSpeaker == null || _isHandlingTurn) {
      return;
    }
    if (status == 'done' || status == 'notListening') {
      _restartTimer?.cancel();
      _restartTimer = Timer(const Duration(milliseconds: 450), _startSession);
    }
  }

  Language _sourceLanguageFor(ConversationSpeaker speaker) {
    return speaker == ConversationSpeaker.personA
        ? state.personALanguage
        : state.personBLanguage;
  }

  Language _targetLanguageFor(ConversationSpeaker speaker) {
    return speaker == ConversationSpeaker.personA
        ? state.personBLanguage
        : state.personALanguage;
  }

  @override
  void dispose() {
    _restartTimer?.cancel();
    _speechService.stopListening();
    _textToSpeechService.stop();
    super.dispose();
  }
}

class ConversationViewState {
  const ConversationViewState({
    required this.personALanguage,
    required this.personBLanguage,
    this.turns = const [],
    this.activeSpeaker,
    this.liveTranscript = '',
    this.status = 'idle',
    this.isListening = false,
    this.isTranslating = false,
    this.errorMessage,
  });

  factory ConversationViewState.initial() {
    return const ConversationViewState(
      personALanguage: Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      ),
      personBLanguage: Language(
        code: 'es',
        name: 'Spanish',
        nativeName: 'Espanol',
      ),
    );
  }

  final Language personALanguage;
  final Language personBLanguage;
  final List<ConversationTurn> turns;
  final ConversationSpeaker? activeSpeaker;
  final String liveTranscript;
  final String status;
  final bool isListening;
  final bool isTranslating;
  final String? errorMessage;

  ConversationViewState copyWith({
    Language? personALanguage,
    Language? personBLanguage,
    List<ConversationTurn>? turns,
    ConversationSpeaker? activeSpeaker,
    bool clearActiveSpeaker = false,
    String? liveTranscript,
    String? status,
    bool? isListening,
    bool? isTranslating,
    String? errorMessage,
  }) {
    return ConversationViewState(
      personALanguage: personALanguage ?? this.personALanguage,
      personBLanguage: personBLanguage ?? this.personBLanguage,
      turns: turns ?? this.turns,
      activeSpeaker:
          clearActiveSpeaker ? null : activeSpeaker ?? this.activeSpeaker,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      status: status ?? this.status,
      isListening: isListening ?? this.isListening,
      isTranslating: isTranslating ?? this.isTranslating,
      errorMessage: errorMessage,
    );
  }
}

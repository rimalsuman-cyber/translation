import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/text_to_speech_voice.dart';
import '../services/device_text_to_speech_service.dart';
import '../services/text_to_speech_service.dart';

final textToSpeechServiceProvider = Provider<TextToSpeechService>((ref) {
  final service = DeviceTextToSpeechService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final textToSpeechViewModelProvider =
    StateNotifierProvider<TextToSpeechViewModel, TextToSpeechViewState>((ref) {
  return TextToSpeechViewModel(ref.watch(textToSpeechServiceProvider));
});

class TextToSpeechViewModel extends StateNotifier<TextToSpeechViewState> {
  TextToSpeechViewModel(this._service) : super(const TextToSpeechViewState());

  final TextToSpeechService _service;
  String? _lastSpokenText;
  String? _lastLanguageCode;

  Future<void> loadVoices() async {
    if (state.voices.isNotEmpty || state.isLoadingVoices) {
      return;
    }
    state = state.copyWith(isLoadingVoices: true, errorMessage: null);
    try {
      final voices = await _service.availableVoices();
      state = state.copyWith(isLoadingVoices: false, voices: voices);
    } catch (error) {
      state = state.copyWith(
        isLoadingVoices: false,
        errorMessage: error.toString(),
      );
    }
  }

  void selectVoice(String? voiceId) {
    state = state.copyWith(
      selectedVoiceId: voiceId,
      clearSelectedVoice: voiceId == null,
      errorMessage: null,
    );
  }

  void updateSpeed(double value) {
    state = state.copyWith(speed: value);
  }

  void updatePitch(double value) {
    state = state.copyWith(pitch: value);
  }

  void updateVolume(double value) {
    state = state.copyWith(volume: value);
  }

  void toggleAutoPlay(bool value) {
    state = state.copyWith(autoPlay: value);
  }

  Future<void> speak({
    required String text,
    required String languageCode,
  }) async {
    state = state.copyWith(isSpeaking: true, errorMessage: null);
    try {
      _lastSpokenText = text;
      _lastLanguageCode = languageCode;
      final installed = await _service.isLanguageInstalled(languageCode);
      await _service.speak(
        text: text,
        languageCode: languageCode,
        voice: selectedVoice,
        speed: state.speed,
        pitch: state.pitch,
        volume: state.volume,
      );
      state = state.copyWith(
        isSpeaking: false,
        isOfflineVoiceAvailable: installed || selectedVoice?.isOfflineAvailable == true,
      );
    } catch (error) {
      state = state.copyWith(
        isSpeaking: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> replay() async {
    final text = _lastSpokenText;
    final languageCode = _lastLanguageCode;
    if (text == null || languageCode == null) {
      state = state.copyWith(errorMessage: 'Nothing has been spoken yet.');
      return;
    }
    await speak(text: text, languageCode: languageCode);
  }

  Future<void> stop() async {
    await _service.stop();
    state = state.copyWith(isSpeaking: false);
  }

  TextToSpeechVoice? get selectedVoice {
    final selectedVoiceId = state.selectedVoiceId;
    if (selectedVoiceId == null) {
      return null;
    }
    return state.voices
        .where((voice) => voice.id == selectedVoiceId)
        .cast<TextToSpeechVoice?>()
        .firstOrNull;
  }
}

class TextToSpeechViewState {
  const TextToSpeechViewState({
    this.voices = const [],
    this.selectedVoiceId,
    this.speed = 0.5,
    this.pitch = 1,
    this.volume = 1,
    this.autoPlay = false,
    this.isSpeaking = false,
    this.isLoadingVoices = false,
    this.isOfflineVoiceAvailable = false,
    this.errorMessage,
  });

  final List<TextToSpeechVoice> voices;
  final String? selectedVoiceId;
  final double speed;
  final double pitch;
  final double volume;
  final bool autoPlay;
  final bool isSpeaking;
  final bool isLoadingVoices;
  final bool isOfflineVoiceAvailable;
  final String? errorMessage;

  TextToSpeechViewState copyWith({
    List<TextToSpeechVoice>? voices,
    String? selectedVoiceId,
    bool clearSelectedVoice = false,
    double? speed,
    double? pitch,
    double? volume,
    bool? autoPlay,
    bool? isSpeaking,
    bool? isLoadingVoices,
    bool? isOfflineVoiceAvailable,
    String? errorMessage,
  }) {
    return TextToSpeechViewState(
      voices: voices ?? this.voices,
      selectedVoiceId:
          clearSelectedVoice ? null : selectedVoiceId ?? this.selectedVoiceId,
      speed: speed ?? this.speed,
      pitch: pitch ?? this.pitch,
      volume: volume ?? this.volume,
      autoPlay: autoPlay ?? this.autoPlay,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isLoadingVoices: isLoadingVoices ?? this.isLoadingVoices,
      isOfflineVoiceAvailable:
          isOfflineVoiceAvailable ?? this.isOfflineVoiceAvailable,
      errorMessage: errorMessage,
    );
  }
}

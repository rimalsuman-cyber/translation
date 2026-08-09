import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/api_config.dart';
import '../models/translation_record.dart';
import '../models/translation_response.dart';
import '../database/translation_cache_service.dart';
import '../repositories/cached_translation_repository.dart';
import '../repositories/google_translation_repository.dart';
import '../repositories/translation_repository.dart';
import '../services/deepl_translation_service.dart';
import '../services/google_translation_service.dart';
import '../services/libre_translation_service.dart';
import '../services/my_memory_translation_service.dart';
import '../services/translation_service.dart';
import 'translation_memory_providers.dart';

final translationServiceProvider = Provider<TranslationService>((ref) {
  if (ApiConfig.useGoogleTranslation) {
    return GoogleTranslationService();
  }
  if (ApiConfig.useLibreTranslation) {
    return LibreTranslationService();
  }
  if (ApiConfig.useDeepLTranslation) {
    return DeepLTranslationService();
  }
  return MyMemoryTranslationService();
});

final translationRepositoryProvider = Provider<TranslationRepository>((ref) {
  return CachedTranslationRepository(
    GoogleTranslationRepository(ref.watch(translationServiceProvider)),
    TranslationCacheService(),
  );
});

final translateViewModelProvider =
    StateNotifierProvider<TranslateViewModel, TranslateViewState>((ref) {
  return TranslateViewModel(
    ref.watch(translationRepositoryProvider),
    ref.read(translationMemoryViewModelProvider.notifier),
  );
});

class TranslateViewModel extends StateNotifier<TranslateViewState> {
  TranslateViewModel(this._repository, this._memoryViewModel)
      : super(const TranslateViewState());

  final TranslationRepository _repository;
  final TranslationMemoryViewModel _memoryViewModel;

  void updateInput(String value) {
    state = state.copyWith(inputText: value, errorMessage: null);
  }

  void clear() {
    state = const TranslateViewState();
  }

  Future<void> translate({
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) async {
    if (state.inputText.trim().isEmpty) {
      state = state.copyWith(
        translatedText: '',
        clearResponse: true,
        errorMessage: 'Enter text before translating.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final paragraphs = state.inputText
          .split(RegExp(r'\n\s*\n'))
          .map((paragraph) => paragraph.trim())
          .where((paragraph) => paragraph.isNotEmpty)
          .toList(growable: false);

      final response = await _repository.translateParagraphs(
        paragraphs: paragraphs,
        targetLanguageCode: targetLanguageCode,
        sourceLanguageCode: sourceLanguageCode,
      );
      state = state.copyWith(
        isLoading: false,
        response: response,
        translatedText: response.translatedText,
        errorMessage: null,
      );
      await _memoryViewModel.saveRecent(
        TranslationRecord(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          sourceText: state.inputText,
          translatedText: response.translatedText,
          sourceLanguageCode: response.detectedLanguage?.languageCode ??
              sourceLanguageCode ??
              'auto',
          targetLanguageCode: targetLanguageCode,
          createdAt: DateTime.now(),
        ),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            '${error.toString()} Cached translations remain available offline.',
      );
    }
  }

  Future<void> saveCurrentAsFavorite({
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) async {
    if (state.inputText.trim().isEmpty || state.translatedText.trim().isEmpty) {
      return;
    }
    await _memoryViewModel.saveRecent(
      TranslationRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        sourceText: state.inputText,
        translatedText: state.translatedText,
        sourceLanguageCode: state.response?.detectedLanguage?.languageCode ??
            sourceLanguageCode ??
            'auto',
        targetLanguageCode: targetLanguageCode,
        createdAt: DateTime.now(),
        isFavorite: true,
      ),
    );
  }
}

class TranslateViewState {
  const TranslateViewState({
    this.inputText = '',
    this.translatedText = '',
    this.response,
    this.isLoading = false,
    this.errorMessage,
  });

  final String inputText;
  final String translatedText;
  final TranslationResponse? response;
  final bool isLoading;
  final String? errorMessage;

  TranslateViewState copyWith({
    String? inputText,
    String? translatedText,
    TranslationResponse? response,
    bool clearResponse = false,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TranslateViewState(
      inputText: inputText ?? this.inputText,
      translatedText: translatedText ?? this.translatedText,
      response: clearResponse ? null : response ?? this.response,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

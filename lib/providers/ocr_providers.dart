import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ocr_language.dart';
import '../models/ocr_result.dart';
import '../models/translation_response.dart';
import '../repositories/translation_repository.dart';
import '../services/mlkit_ocr_service.dart';
import '../services/ocr_service.dart';
import 'translation_providers.dart';

final ocrServiceProvider = Provider<OcrService>((ref) {
  return MlkitOcrService();
});

final ocrViewModelProvider =
    StateNotifierProvider<OcrViewModel, OcrViewState>((ref) {
  return OcrViewModel(
    ref.watch(ocrServiceProvider),
    ref.watch(translationRepositoryProvider),
    ref.read(translateViewModelProvider.notifier),
  );
});

class OcrViewModel extends StateNotifier<OcrViewState> {
  OcrViewModel(
    this._ocrService,
    this._translationRepository,
    this._translateViewModel,
  ) : super(const OcrViewState());

  final OcrService _ocrService;
  final TranslationRepository _translationRepository;
  final TranslateViewModel _translateViewModel;

  void selectLanguage(OcrLanguage language) {
    state = state.copyWith(language: language, errorMessage: null);
  }

  Future<void> pickCamera() async {
    await _pickImage(_ocrService.pickFromCamera);
  }

  Future<void> pickGallery() async {
    await _pickImage(_ocrService.pickFromGallery);
  }

  Future<void> cropSelectedImage() async {
    final image = state.image;
    if (image == null) {
      state = state.copyWith(errorMessage: 'Choose an image before cropping.');
      return;
    }

    state = state.copyWith(isProcessing: true, errorMessage: null);
    try {
      final cropped = await _ocrService.cropImage(image);
      state = state.copyWith(
        isProcessing: false,
        image: cropped ?? image,
      );
    } catch (error) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> extractText() async {
    final image = state.image;
    if (image == null) {
      state = state.copyWith(errorMessage: 'Choose an image before OCR.');
      return;
    }

    state = state.copyWith(isProcessing: true, errorMessage: null);
    try {
      final result = await _ocrService.extractText(
        image: image,
        language: state.language,
      );
      _translateViewModel.updateInput(result.text);
      state = state.copyWith(isProcessing: false, result: result);
    } catch (error) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> translateExtractedText({required String targetLanguageCode}) async {
    final text = state.result?.text.trim() ?? '';
    if (text.isEmpty) {
      state = state.copyWith(errorMessage: 'Extract text before translating.');
      return;
    }

    state = state.copyWith(isTranslating: true, errorMessage: null);
    try {
      final response = await _translationRepository.translateText(
        text: text,
        targetLanguageCode: targetLanguageCode,
      );
      state = state.copyWith(isTranslating: false, translation: response);
    } catch (error) {
      state = state.copyWith(
        isTranslating: false,
        errorMessage: error.toString(),
      );
    }
  }

  void sendToTranslatePage() {
    final text = state.result?.text.trim() ?? '';
    if (text.isNotEmpty) {
      _translateViewModel.updateInput(text);
    }
  }

  Future<void> _pickImage(Future<XFile?> Function() picker) async {
    state = state.copyWith(isProcessing: true, errorMessage: null);
    try {
      final image = await picker();
      state = state.copyWith(
        isProcessing: false,
        image: image,
        clearResult: true,
        clearTranslation: true,
      );
    } catch (error) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: error.toString(),
      );
    }
  }
}

class OcrViewState {
  const OcrViewState({
    this.language = OcrLanguage.latin,
    this.image,
    this.result,
    this.translation,
    this.isProcessing = false,
    this.isTranslating = false,
    this.errorMessage,
  });

  final OcrLanguage language;
  final XFile? image;
  final OcrResult? result;
  final TranslationResponse? translation;
  final bool isProcessing;
  final bool isTranslating;
  final String? errorMessage;

  OcrViewState copyWith({
    OcrLanguage? language,
    XFile? image,
    OcrResult? result,
    TranslationResponse? translation,
    bool clearResult = false,
    bool clearTranslation = false,
    bool? isProcessing,
    bool? isTranslating,
    String? errorMessage,
  }) {
    return OcrViewState(
      language: language ?? this.language,
      image: image ?? this.image,
      result: clearResult ? null : result ?? this.result,
      translation: clearTranslation ? null : translation ?? this.translation,
      isProcessing: isProcessing ?? this.isProcessing,
      isTranslating: isTranslating ?? this.isTranslating,
      errorMessage: errorMessage,
    );
  }
}

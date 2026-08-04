import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../models/language.dart';

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, HomeViewState>((ref) {
  return HomeViewModel();
});

class HomeViewModel extends StateNotifier<HomeViewState> {
  HomeViewModel() : super(HomeViewState.initial());

  void setSourceLanguage(Language language) {
    state = state.copyWith(sourceLanguage: language);
  }

  void setTargetLanguage(Language language) {
    state = state.copyWith(targetLanguage: language);
  }

  void swapLanguages() {
    state = state.copyWith(
      sourceLanguage: state.targetLanguage,
      targetLanguage: state.sourceLanguage,
    );
  }
}

class HomeViewState {
  const HomeViewState({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  factory HomeViewState.initial() {
    return const HomeViewState(
      sourceLanguage: Language(
        code: 'en',
        name: AppConstants.defaultSourceLanguage,
        nativeName: 'English',
      ),
      targetLanguage: Language(
        code: 'es',
        name: AppConstants.defaultTargetLanguage,
        nativeName: 'Espanol',
      ),
    );
  }

  final Language sourceLanguage;
  final Language targetLanguage;

  HomeViewState copyWith({
    Language? sourceLanguage,
    Language? targetLanguage,
  }) {
    return HomeViewState(
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
    );
  }
}

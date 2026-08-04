import '../../models/language.dart';

class SupportedLanguages {
  const SupportedLanguages._();

  static const values = [
    Language(code: 'en', name: 'English', nativeName: 'English'),
    Language(code: 'es', name: 'Spanish', nativeName: 'Espanol'),
    Language(code: 'fr', name: 'French', nativeName: 'Francais'),
    Language(code: 'de', name: 'German', nativeName: 'Deutsch'),
    Language(code: 'it', name: 'Italian', nativeName: 'Italiano'),
    Language(code: 'ja', name: 'Japanese', nativeName: 'Japanese'),
    Language(code: 'ko', name: 'Korean', nativeName: 'Korean'),
    Language(code: 'zh', name: 'Chinese', nativeName: 'Chinese'),
    Language(code: 'hi', name: 'Hindi', nativeName: 'Hindi'),
  ];
}

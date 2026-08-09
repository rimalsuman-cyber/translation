class ApiConfig {
  const ApiConfig._();

  static const translationProvider = String.fromEnvironment(
    'TRANSLATION_PROVIDER',
    defaultValue: 'mymemory',
  );

  static const googleTranslateApiKey = String.fromEnvironment(
    'GOOGLE_TRANSLATE_API_KEY',
  );

  static const libreTranslateBaseUrl = String.fromEnvironment(
    'LIBRE_TRANSLATE_BASE_URL',
    defaultValue: 'https://libretranslate.com',
  );

  static const libreTranslateApiKey = String.fromEnvironment(
    'LIBRE_TRANSLATE_API_KEY',
  );

  static const myMemoryBaseUrl = String.fromEnvironment(
    'MYMEMORY_BASE_URL',
    defaultValue: 'https://api.mymemory.translated.net/get',
  );

  static const deeplApiKey = String.fromEnvironment('DEEPL_API_KEY');

  static bool get useGoogleTranslation =>
      translationProvider.trim().toLowerCase() == 'google';

  static bool get useLibreTranslation =>
      translationProvider.trim().toLowerCase() == 'libre';

  static bool get useDeepLTranslation =>
      translationProvider.trim().toLowerCase() == 'deepl';

  static bool get hasGoogleTranslateApiKey =>
      googleTranslateApiKey.trim().isNotEmpty;

  static String get maskedGoogleTranslateApiKey {
    final key = googleTranslateApiKey.trim();
    if (key.isEmpty) {
      return 'not configured';
    }
    if (key.length <= 8) {
      return 'configured';
    }
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }

  static String get maskedLibreTranslateApiKey {
    final key = libreTranslateApiKey.trim();
    if (key.isEmpty) {
      return 'not configured';
    }
    if (key.length <= 8) {
      return 'configured';
    }
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }

  static String get maskedDeepLApiKey {
    final key = deeplApiKey.trim();
    if (key.isEmpty) {
      return 'not configured';
    }
    if (key.length <= 8) {
      return 'configured';
    }
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }
}

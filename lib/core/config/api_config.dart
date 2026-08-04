class ApiConfig {
  const ApiConfig._();

  static const googleTranslateApiKey = String.fromEnvironment(
    'GOOGLE_TRANSLATE_API_KEY',
  );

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
}

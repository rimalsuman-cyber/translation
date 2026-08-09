import 'language.dart';

enum AppThemeMode {
  system,
  dark,
  light;

  String get label {
    return switch (this) {
      AppThemeMode.system => 'System',
      AppThemeMode.dark => 'Dark',
      AppThemeMode.light => 'Light',
    };
  }
}

class AppSettings {
  const AppSettings({
    required this.defaultSourceLanguage,
    required this.defaultTargetLanguage,
    this.themeMode = AppThemeMode.dark,
    this.voiceId,
    this.speechSpeed = 0.5,
    this.autoSpeak = false,
    this.autoCopy = false,
    this.fontSize = 16,
    this.notificationsEnabled = false,
    this.privacyMode = false,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      defaultSourceLanguage: Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      ),
      defaultTargetLanguage: Language(
        code: 'es',
        name: 'Spanish',
        nativeName: 'Espanol',
      ),
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final defaults = AppSettings.defaults();
    return AppSettings(
      defaultSourceLanguage: _languageFromJson(
        json['defaultSourceLanguage'] as Map?,
        defaults.defaultSourceLanguage,
      ),
      defaultTargetLanguage: _languageFromJson(
        json['defaultTargetLanguage'] as Map?,
        defaults.defaultTargetLanguage,
      ),
      themeMode: AppThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => AppThemeMode.dark,
      ),
      voiceId: json['voiceId'] as String?,
      speechSpeed: (json['speechSpeed'] as num?)?.toDouble() ?? 0.5,
      autoSpeak: json['autoSpeak'] as bool? ?? false,
      autoCopy: json['autoCopy'] as bool? ?? false,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      privacyMode: json['privacyMode'] as bool? ?? false,
    );
  }

  final Language defaultSourceLanguage;
  final Language defaultTargetLanguage;
  final AppThemeMode themeMode;
  final String? voiceId;
  final double speechSpeed;
  final bool autoSpeak;
  final bool autoCopy;
  final double fontSize;
  final bool notificationsEnabled;
  final bool privacyMode;

  Map<String, dynamic> toJson() {
    return {
      'defaultSourceLanguage': _languageToJson(defaultSourceLanguage),
      'defaultTargetLanguage': _languageToJson(defaultTargetLanguage),
      'themeMode': themeMode.name,
      'voiceId': voiceId,
      'speechSpeed': speechSpeed,
      'autoSpeak': autoSpeak,
      'autoCopy': autoCopy,
      'fontSize': fontSize,
      'notificationsEnabled': notificationsEnabled,
      'privacyMode': privacyMode,
    };
  }

  AppSettings copyWith({
    Language? defaultSourceLanguage,
    Language? defaultTargetLanguage,
    AppThemeMode? themeMode,
    String? voiceId,
    bool clearVoice = false,
    double? speechSpeed,
    bool? autoSpeak,
    bool? autoCopy,
    double? fontSize,
    bool? notificationsEnabled,
    bool? privacyMode,
  }) {
    return AppSettings(
      defaultSourceLanguage:
          defaultSourceLanguage ?? this.defaultSourceLanguage,
      defaultTargetLanguage:
          defaultTargetLanguage ?? this.defaultTargetLanguage,
      themeMode: themeMode ?? this.themeMode,
      voiceId: clearVoice ? null : voiceId ?? this.voiceId,
      speechSpeed: speechSpeed ?? this.speechSpeed,
      autoSpeak: autoSpeak ?? this.autoSpeak,
      autoCopy: autoCopy ?? this.autoCopy,
      fontSize: fontSize ?? this.fontSize,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      privacyMode: privacyMode ?? this.privacyMode,
    );
  }

  static Language _languageFromJson(Map? json, Language fallback) {
    if (json == null) {
      return fallback;
    }
    return Language(
      code: json['code'] as String? ?? fallback.code,
      name: json['name'] as String? ?? fallback.name,
      nativeName: json['nativeName'] as String? ?? fallback.nativeName,
    );
  }

  static Map<String, dynamic> _languageToJson(Language language) {
    return {
      'code': language.code,
      'name': language.name,
      'nativeName': language.nativeName,
    };
  }
}

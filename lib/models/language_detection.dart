class LanguageDetection {
  const LanguageDetection({
    required this.languageCode,
    required this.confidence,
    required this.isReliable,
  });

  factory LanguageDetection.fromJson(Map<String, dynamic> json) {
    return LanguageDetection(
      languageCode: json['language'] as String? ?? 'und',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      isReliable: json['isReliable'] as bool? ?? false,
    );
  }

  final String languageCode;
  final double confidence;
  final bool isReliable;
}

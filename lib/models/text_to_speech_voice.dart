class TextToSpeechVoice {
  const TextToSpeechVoice({
    required this.name,
    required this.locale,
    this.identifier,
    this.gender,
    this.quality,
    this.isNetworkRequired = false,
  });

  factory TextToSpeechVoice.fromJson(Map<dynamic, dynamic> json) {
    final features = json['features'];
    final networkRequired = json['network_required'] == true ||
        features is List && features.contains('networkTts');

    return TextToSpeechVoice(
      name: json['name'] as String? ?? 'System voice',
      locale: json['locale'] as String? ?? '',
      identifier: json['identifier'] as String?,
      gender: json['gender'] as String?,
      quality: json['quality']?.toString(),
      isNetworkRequired: networkRequired,
    );
  }

  final String name;
  final String locale;
  final String? identifier;
  final String? gender;
  final String? quality;
  final bool isNetworkRequired;

  bool get isOfflineAvailable => !isNetworkRequired;

  String get id => identifier ?? '$name::$locale';
}

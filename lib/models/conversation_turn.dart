enum ConversationSpeaker { personA, personB }

class ConversationTurn {
  const ConversationTurn({
    required this.speaker,
    required this.sourceLanguageCode,
    required this.targetLanguageCode,
    required this.originalText,
    required this.translatedText,
  });

  final ConversationSpeaker speaker;
  final String sourceLanguageCode;
  final String targetLanguageCode;
  final String originalText;
  final String translatedText;
}

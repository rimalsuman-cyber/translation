enum OcrLanguage {
  latin,
  chinese,
  devanagari,
  japanese,
  korean;

  String get label {
    return switch (this) {
      OcrLanguage.latin => 'Latin',
      OcrLanguage.chinese => 'Chinese',
      OcrLanguage.devanagari => 'Devanagari',
      OcrLanguage.japanese => 'Japanese',
      OcrLanguage.korean => 'Korean',
    };
  }
}

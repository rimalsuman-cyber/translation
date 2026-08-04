import 'ocr_language.dart';
import 'ocr_text_block.dart';

class OcrResult {
  const OcrResult({
    required this.text,
    required this.blocks,
    required this.language,
  });

  final String text;
  final List<OcrTextBlock> blocks;
  final OcrLanguage language;
}

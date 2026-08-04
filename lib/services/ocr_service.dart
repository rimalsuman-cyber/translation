import 'package:image_picker/image_picker.dart';

import '../models/ocr_language.dart';
import '../models/ocr_result.dart';

abstract interface class OcrService {
  Future<XFile?> pickFromCamera();

  Future<XFile?> pickFromGallery();

  Future<XFile?> cropImage(XFile image);

  Future<OcrResult> extractText({
    required XFile image,
    required OcrLanguage language,
  });
}

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../core/errors/translation_exception.dart';
import '../models/ocr_language.dart';
import '../models/ocr_result.dart';
import '../models/ocr_text_block.dart';
import 'ocr_service.dart';

class MlkitOcrService implements OcrService {
  MlkitOcrService({
    ImagePicker? imagePicker,
    ImageCropper? imageCropper,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _imageCropper = imageCropper ?? ImageCropper();

  final ImagePicker _imagePicker;
  final ImageCropper _imageCropper;

  @override
  Future<XFile?> pickFromCamera() {
    return _imagePicker.pickImage(source: ImageSource.camera);
  }

  @override
  Future<XFile?> pickFromGallery() {
    return _imagePicker.pickImage(source: ImageSource.gallery);
  }

  @override
  Future<XFile?> cropImage(XFile image) async {
    final cropped = await _imageCropper.cropImage(
      sourcePath: image.path,
      compressQuality: 92,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop image',
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Crop image'),
      ],
    );
    if (cropped == null) {
      return null;
    }
    return XFile(cropped.path);
  }

  @override
  Future<OcrResult> extractText({
    required XFile image,
    required OcrLanguage language,
  }) async {
    if (kIsWeb) {
      throw const TranslationException(
        'ML Kit OCR is available on Android and iOS only.',
      );
    }

    final recognizer = TextRecognizer(script: _scriptFor(language));
    try {
      final recognizedText = await recognizer.processImage(
        InputImage.fromFilePath(image.path),
      );
      return OcrResult(
        text: recognizedText.text,
        language: language,
        blocks: recognizedText.blocks
            .map(
              (block) => OcrTextBlock(
                text: block.text,
                boundingBox: block.boundingBox,
                languages: block.recognizedLanguages,
              ),
            )
            .toList(growable: false),
      );
    } finally {
      await recognizer.close();
    }
  }

  TextRecognitionScript _scriptFor(OcrLanguage language) {
    return switch (language) {
      OcrLanguage.latin => TextRecognitionScript.latin,
      OcrLanguage.chinese => TextRecognitionScript.chinese,
      OcrLanguage.devanagari => TextRecognitionScript.devanagiri,
      OcrLanguage.japanese => TextRecognitionScript.japanese,
      OcrLanguage.korean => TextRecognitionScript.korean,
    };
  }
}

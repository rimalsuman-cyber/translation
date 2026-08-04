import 'package:flutter/material.dart';

class OcrTextBlock {
  const OcrTextBlock({
    required this.text,
    required this.boundingBox,
    required this.languages,
  });

  final String text;
  final Rect boundingBox;
  final List<String> languages;
}

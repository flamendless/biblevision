import 'dart:typed_data';

import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:bible_vision/data/datasources/ocr_service.dart';

class WebOcrService implements OcrService {
  @override
  Future<String> recognizeText(String imagePath) async {
    final result = await FlutterTesseractOcr.extractText(imagePath);
    return result;
  }

  @override
  Future<String> recognizeTextFromBytes(Uint8List imageBytes) async {
    // For web, we need to pass the image as a base64 data URL or blob URL
    // FlutterTesseractOcr.extractText expects a path or URL
    throw UnimplementedError('Use recognizeText with a file path on web');
  }

  @override
  void dispose() {}
}

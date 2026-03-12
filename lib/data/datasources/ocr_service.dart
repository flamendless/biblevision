import 'dart:io';

import 'package:flutter/foundation.dart';

import 'web_ocr_service.dart' show WebOcrService;
import 'mlkit_ocr_service.dart' show MlKitOcrService;

abstract class OcrService {
  Future<String> recognizeText(String imagePath);
  Future<String> recognizeTextFromBytes(Uint8List imageBytes);
  void dispose();
}

class OcrServiceFactory {
  static OcrService create() {
    if (kIsWeb) {
      return WebOcrService();
    } else if (Platform.isAndroid || Platform.isIOS) {
      return MlKitOcrService();
    } else {
      throw UnsupportedError('Platform not supported');
    }
  }
}

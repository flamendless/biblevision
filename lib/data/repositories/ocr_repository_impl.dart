import 'dart:typed_data';

import 'package:bible_vision/data/datasources/ocr_service.dart';
import 'package:bible_vision/domain/repositories/ocr_repository.dart';

class OcrRepositoryImpl implements OcrRepository {
  final OcrService _service;

  OcrRepositoryImpl({required OcrService service}) : _service = service;

  @override
  Future<String> recognizeText(String imagePath) {
    return _service.recognizeText(imagePath);
  }

  @override
  Future<String> recognizeTextFromBytes(Uint8List imageBytes) {
    return _service.recognizeTextFromBytes(imageBytes);
  }
}

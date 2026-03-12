import 'dart:ui';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:bible_vision/data/datasources/ocr_service.dart';

class MlKitOcrService implements OcrService {
  final TextRecognizer _textRecognizer;

  MlKitOcrService() : _textRecognizer = TextRecognizer();

  @override
  Future<String> recognizeText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    return recognizedText.text;
  }

  @override
  Future<String> recognizeTextFromBytes(Uint8List imageBytes) async {
    final inputImage = InputImage.fromBytes(
      bytes: imageBytes,
      metadata: InputImageMetadata(
        size: const Size(1920, 1080),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.nv21,
        bytesPerRow: 1920,
      ),
    );
    final recognizedText = await _textRecognizer.processImage(inputImage);
    return recognizedText.text;
  }

  @override
  void dispose() {
    _textRecognizer.close();
  }
}

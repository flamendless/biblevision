import 'dart:typed_data';

abstract class OcrRepository {
  Future<String> recognizeText(String imagePath);

  Future<String> recognizeTextFromBytes(Uint8List imageBytes);
}

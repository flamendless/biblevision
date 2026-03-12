import 'dart:typed_data';

import 'package:bible_vision/domain/entities/bible_verse.dart';
import 'package:bible_vision/domain/repositories/ocr_repository.dart';
import 'package:bible_vision/domain/use_cases/extract_references_use_case.dart';
import 'package:bible_vision/domain/use_cases/get_verses_use_case.dart';

class ScanImageUseCase {
  final OcrRepository _ocrRepository;
  final ExtractReferencesUseCase _extractReferencesUseCase;
  final GetVersesUseCase _getVersesUseCase;

  ScanImageUseCase({
    required OcrRepository ocrRepository,
    required ExtractReferencesUseCase extractReferencesUseCase,
    required GetVersesUseCase getVersesUseCase,
  })  : _ocrRepository = ocrRepository,
        _extractReferencesUseCase = extractReferencesUseCase,
        _getVersesUseCase = getVersesUseCase;

  Future<ScanResult> execute({
    String? imagePath,
    Uint8List? imageBytes,
    required String translationCode,
  }) async {
    String ocrText;

    if (imagePath != null) {
      ocrText = await _ocrRepository.recognizeText(imagePath);
    } else if (imageBytes != null) {
      ocrText = await _ocrRepository.recognizeTextFromBytes(imageBytes);
    } else {
      throw ArgumentError('Either imagePath or imageBytes must be provided');
    }

    final references = _extractReferencesUseCase.execute(ocrText);
    final verses = await _getVersesUseCase.execute(references, translationCode);

    return ScanResult(
      rawOcrText: ocrText,
      references: references,
      verses: verses,
    );
  }
}

class ScanResult {
  final String rawOcrText;
  final List<dynamic> references;
  final List<BibleVerse> verses;

  const ScanResult({
    required this.rawOcrText,
    required this.references,
    required this.verses,
  });
}

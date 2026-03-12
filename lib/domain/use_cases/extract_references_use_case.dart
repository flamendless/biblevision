import 'package:bible_vision/domain/entities/verse_reference.dart';
import 'package:bible_vision/core/reference_parser.dart';

class ExtractReferencesUseCase {
  final ReferenceParser _parser;

  ExtractReferencesUseCase({ReferenceParser? parser})
      : _parser = parser ?? ReferenceParser();

  List<VerseReference> execute(String ocrText) {
    if (ocrText.isEmpty) return [];
    return _parser.parse(ocrText);
  }
}

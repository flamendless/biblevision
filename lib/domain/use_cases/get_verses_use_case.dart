import 'package:bible_vision/domain/entities/bible_verse.dart';
import 'package:bible_vision/domain/entities/verse_reference.dart';
import 'package:bible_vision/domain/repositories/bible_repository.dart';

class GetVersesUseCase {
  final BibleRepository _repository;

  GetVersesUseCase({required BibleRepository repository})
      : _repository = repository;

  Future<List<BibleVerse>> execute(
    List<VerseReference> references,
    String translationCode,
  ) async {
    if (references.isEmpty) return [];
    return _repository.getVerses(references, translationCode);
  }
}

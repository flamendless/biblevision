import 'package:bible_vision/domain/entities/bible_verse.dart';
import 'package:bible_vision/domain/entities/verse_reference.dart';

abstract class BibleRepository {
  Future<List<BibleVerse>> getVerses(
    List<VerseReference> references,
    String translationCode,
  );

  Future<List<String>> getAvailableTranslations();

  Future<BibleVerse?> getVerse(
    VerseReference reference,
    String translationCode,
  );
}

import 'package:bible_vision/core/book_abbreviations.dart';
import 'package:bible_vision/core/text_normalizer.dart';
import 'package:bible_vision/domain/entities/verse_reference.dart';

class ReferenceParser {
  static final RegExp _pattern = RegExp(
    r'(?:([1-3])\s*)?([a-zA-Z]+)\s*(\d{1,3})[:\.](\d{1,3})(?:\s*[,\-]\s*([1-3]\s*[a-zA-Z]+\s*\d{1,3}[:\.]?\d{1,3}\b)|\s*(?:and|,)?\s*([1-3]\s*[a-zA-Z]+\s*\d{1,3}[:\.]?\d{1,3}\b)|\s*(?:and|,)?\s*([a-zA-Z]+\s*\d{1,3}[:\.]?\d{1,3}\b))*',
    caseSensitive: false,
  );

  static final RegExp _simplePattern = RegExp(
    r'(?:([1-3])\s*)?([a-zA-Z]+)\s*(\d{1,3})[:\.](\d{1,3})(?:\s*[-–]\s*(\d{1,3}))?',
    caseSensitive: false,
  );

  List<VerseReference> parse(String input) {
    final normalized = TextNormalizer.normalize(input);
    final references = <VerseReference>[];
    final seen = <String>{};

    final matches = _simplePattern.allMatches(normalized);
    for (final match in matches) {
      final ref = _parseMatch(match);
      if (ref != null) {
        final key = '${ref.book}:${ref.chapter}:${ref.verse}';
        if (!seen.contains(key)) {
          seen.add(key);
          references.add(ref);
        }
      }
    }

    return references;
  }

  VerseReference? _parseMatch(RegExpMatch match) {
    final prefix = match.group(1);
    final bookName = match.group(2);
    final chapterStr = match.group(3);
    final verseStr = match.group(4);
    final verseEndStr = match.group(5);

    if (bookName == null || chapterStr == null || verseStr == null) {
      return null;
    }

    final chapter = int.tryParse(chapterStr);
    final verse = int.tryParse(verseStr);
    final verseEnd = verseEndStr != null ? int.tryParse(verseEndStr) : null;

    if (chapter == null || verse == null) return null;
    if (chapter < 1 || chapter > 150) return null;
    if (verse < 1 || verse > 176) return null;
    if (verseEnd != null && (verseEnd < 1 || verseEnd > 176)) return null;

    final bookKey = prefix != null ? '$prefix $bookName' : bookName;
    final normalizedBook = BookAbbreviations.normalize(bookKey);

    if (normalizedBook == null) return null;

    return VerseReference(
      book: normalizedBook,
      chapter: chapter,
      verse: verse,
      verseEnd: verseEnd,
    );
  }
}

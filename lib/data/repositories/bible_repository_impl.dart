import 'package:bible_vision/data/datasources/bible_local_datasource.dart';
import 'package:bible_vision/domain/entities/bible_verse.dart';
import 'package:bible_vision/domain/entities/verse_reference.dart';
import 'package:bible_vision/domain/repositories/bible_repository.dart';

class BibleRepositoryImpl implements BibleRepository {
  final BibleLocalDatasource _datasource;

  BibleRepositoryImpl({required BibleLocalDatasource datasource})
      : _datasource = datasource;

  @override
  Future<List<BibleVerse>> getVerses(
    List<VerseReference> references,
    String translationCode,
  ) async {
    final refs = references
        .map((r) => {
              'book': r.book,
              'chapter': r.chapter,
              'verse': r.verse,
            })
        .toList();

    return _datasource.getVerses(references: refs, translationCode: translationCode);
  }

  @override
  Future<List<String>> getAvailableTranslations() {
    return _datasource.getAvailableTranslations();
  }

  @override
  Future<BibleVerse?> getVerse(
    VerseReference reference,
    String translationCode,
  ) {
    return _datasource.getVerse(
      bookName: reference.book,
      chapter: reference.chapter,
      verse: reference.verse,
      translationCode: translationCode,
    );
  }
}

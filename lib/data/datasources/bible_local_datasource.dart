import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:bible_vision/data/models/bible_verse_model.dart';

class BibleLocalDatasource {
  Database? _database;
  final bool _isWeb = kIsWeb;
  bool _isSeeded = false;

  Future<Database> get database async {
    if (_isWeb) {
      return _createInMemoryDb();
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _createInMemoryDb() async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: _onCreate,
    );
    return db;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'bible.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE translations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        display_name TEXT NOT NULL,
        book_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE verses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        translation_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        FOREIGN KEY (book_id) REFERENCES books(id),
        FOREIGN KEY (translation_id) REFERENCES translations(id)
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_verse_lookup ON verses (book_id, chapter, verse, translation_id)');
    await db.execute('CREATE INDEX idx_book_name ON books (name)');
    await db
        .execute('CREATE INDEX idx_translation_code ON translations (code)');

    await seedKjvDatabase(db);
  }

  Future<void> seedKjvDatabase(Database db) async {
    if (_isSeeded) return;

    final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM translations'));
    if (count != null && count > 0) {
      _isSeeded = true;
      return;
    }

    try {
      final booksJson = await rootBundle.loadString('kjv_books.json');
      final versesJson = await rootBundle.loadString('kjv_verses.json');

      final booksData = json.decode(booksJson) as List;
      final versesData = json.decode(versesJson) as List;

      await db.transaction((txn) async {
        await txn.insert('translations', {
          'code': 'KJV',
          'name': 'King James Version',
        });

        final translationResult = await txn
            .rawQuery('SELECT id FROM translations WHERE code = "KJV"');
        final translationId = translationResult.first['id'] as int;

        final bookIdMap = <String, int>{};
        for (final book in booksData) {
          final bookMap = book as Map<String, dynamic>;
          final id = await txn.insert('books', {
            'name': bookMap['name'],
            'display_name': bookMap['display_name'],
            'book_order': bookMap['book_order'],
          });
          bookIdMap[bookMap['name'] as String] = id;
        }

        final batch = txn.batch();
        for (final verse in versesData) {
          final verseMap = verse as Map<String, dynamic>;
          final bookName = verseMap['book'] as String;
          final bookId = bookIdMap[bookName];
          if (bookId != null) {
            batch.insert('verses', {
              'book_id': bookId,
              'chapter': verseMap['chapter'],
              'verse': verseMap['verse'],
              'translation_id': translationId,
              'text': verseMap['text'],
            });
          }
        }
        await batch.commit(noResult: true);
      });

      _isSeeded = true;
      print('KJV database seeded successfully!');
    } catch (e) {
      print('Error seeding database: $e');
      rethrow;
    }
  }

  Future<void> ensureDatabaseSeeded() async {
    if (_isSeeded) return;
    if (_isWeb) {
      _isSeeded = true;
      return;
    }
    final db = await database;
    await seedKjvDatabase(db);
  }

  Future<List<BibleVerseModel>> getVerses({
    required List<Map<String, dynamic>> references,
    required String translationCode,
  }) async {
    if (_isWeb) {
      return _getVersesFromAssets(references, translationCode);
    }

    await ensureDatabaseSeeded();
    final db = await database;

    final translation = await db.query(
      'translations',
      where: 'code = ?',
      whereArgs: [translationCode],
    );

    if (translation.isEmpty) {
      return [];
    }

    final translationId = translation.first['id'] as int;

    final results = <BibleVerseModel>[];

    for (final ref in references) {
      final bookName = ref['book'] as String;
      final chapter = ref['chapter'] as int;
      final verse = ref['verse'] as int;

      final book = await db.query(
        'books',
        where: 'name = ?',
        whereArgs: [bookName],
      );

      if (book.isEmpty) continue;

      final bookId = book.first['id'] as int;

      final verses = await db.rawQuery('''
        SELECT v.*, b.name as book_name, t.code
        FROM verses v
        JOIN books b ON v.book_id = b.id
        JOIN translations t ON v.translation_id = t.id
        WHERE v.book_id = ? AND v.chapter = ? AND v.verse = ? AND v.translation_id = ?
      ''', [bookId, chapter, verse, translationId]);

      if (verses.isNotEmpty) {
        results.add(BibleVerseModel.fromMap(verses.first));
      }
    }

    return results;
  }

  Future<List<BibleVerseModel>> _getVersesFromAssets(
      List<Map<String, dynamic>> references, String translationCode) async {
    try {
      final versesJson = await rootBundle.loadString('kjv_verses.json');
      final versesData = json.decode(versesJson) as List;

      final versesMap = <String, String>{};
      for (final verse in versesData) {
        final v = verse as Map<String, dynamic>;
        final key = '${v['book']}_${v['chapter']}_${v['verse']}';
        versesMap[key] = v['text'] as String;
      }

      debugPrint(
          'Looking for verses with keys: ${references.map((r) => "${r['book']}_${r['chapter']}_${r['verse']}").toList()}');

      return references.map((ref) {
        final bookName = (ref['book'] as String).toLowerCase();
        final chapter = ref['chapter'];
        final verse = ref['verse'];
        final key = '${bookName}_${chapter}_$verse';
        final text = versesMap[key] ?? 'Verse not found: $key';

        debugPrint('Found text for key $key: $text');

        return BibleVerseModel(
          id: 1,
          book: bookName,
          chapter: chapter,
          verse: verse,
          text: text,
          translationCode: translationCode,
        );
      }).toList();
    } catch (e) {
      print('Error loading verses from assets: $e');
      return [];
    }
  }

  Future<List<String>> getAvailableTranslations() async {
    final db = await database;
    final results = await db.query('translations', columns: ['code']);
    return results.map((r) => r['code'] as String).toList();
  }

  Future<BibleVerseModel?> getVerse({
    required String bookName,
    required int chapter,
    required int verse,
    required String translationCode,
  }) async {
    final db = await database;

    final results = await db.rawQuery('''
      SELECT v.*, b.name as book_name, t.code
      FROM verses v
      JOIN books b ON v.book_id = b.id
      JOIN translations t ON v.translation_id = t.id
      WHERE b.name = ? AND v.chapter = ? AND v.verse = ? AND t.code = ?
    ''', [bookName, chapter, verse, translationCode]);

    if (results.isEmpty) return null;
    return BibleVerseModel.fromMap(results.first);
  }
}

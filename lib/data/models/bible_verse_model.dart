import 'package:bible_vision/domain/entities/bible_verse.dart';

class BibleVerseModel extends BibleVerse {
  const BibleVerseModel({
    super.id,
    required super.book,
    required super.chapter,
    required super.verse,
    required super.text,
    required super.translationCode,
  });

  factory BibleVerseModel.fromMap(Map<String, dynamic> map) {
    return BibleVerseModel(
      id: map['id'] as int?,
      book: map['book_name'] as String,
      chapter: map['chapter'] as int,
      verse: map['verse'] as int,
      text: map['text'] as String,
      translationCode: map['code'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'book': book,
      'chapter': chapter,
      'verse': verse,
      'text': text,
      'translation_code': translationCode,
    };
  }
}

class BibleVerse {
  final int? id;
  final String book;
  final int chapter;
  final int verse;
  final String text;
  final String translationCode;

  const BibleVerse({
    this.id,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.translationCode,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BibleVerse &&
          runtimeType == other.runtimeType &&
          book == other.book &&
          chapter == other.chapter &&
          verse == other.verse &&
          translationCode == other.translationCode;

  @override
  int get hashCode =>
      book.hashCode ^
      chapter.hashCode ^
      verse.hashCode ^
      translationCode.hashCode;

  @override
  String toString() => '$book $chapter:$verse ($translationCode)';
}

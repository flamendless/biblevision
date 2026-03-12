class VerseReference {
  final String book;
  final int chapter;
  final int verse;
  final int? verseEnd;

  const VerseReference({
    required this.book,
    required this.chapter,
    required this.verse,
    this.verseEnd,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerseReference &&
          runtimeType == other.runtimeType &&
          book == other.book &&
          chapter == other.chapter &&
          verse == other.verse;

  @override
  int get hashCode => book.hashCode ^ chapter.hashCode ^ verse.hashCode;

  @override
  String toString() => verseEnd != null
      ? '$book $chapter:$verse-$verseEnd'
      : '$book $chapter:$verse';
}

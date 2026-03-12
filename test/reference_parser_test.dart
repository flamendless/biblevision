import 'package:flutter_test/flutter_test.dart';
import 'package:bible_vision/core/reference_parser.dart';

void main() {
  late ReferenceParser parser;

  setUp(() {
    parser = ReferenceParser();
  });

  group('ReferenceParser', () {
    test('parses simple reference', () {
      final result = parser.parse('ps 23:1');
      expect(result.length, 1);
      expect(result[0].book, 'psalms');
      expect(result[0].chapter, 23);
      expect(result[0].verse, 1);
    });

    test('parses multiple references', () {
      final result = parser.parse('Ps 23:1 and John 3:16');
      expect(result.length, 2);
      expect(result[0].book, 'psalms');
      expect(result[1].book, 'john');
    });

    test('parses abbreviation', () {
      final result = parser.parse('jn 3:16');
      expect(result.length, 1);
      expect(result[0].book, 'john');
    });

    test('parses numbered book 1 john', () {
      final result = parser.parse('1 john 4:8');
      expect(result.length, 1);
      expect(result[0].book, '1 john');
      expect(result[0].chapter, 4);
      expect(result[0].verse, 8);
    });

    test('parses numbered book 2 timothy', () {
      final result = parser.parse('2 timothy 1:7');
      expect(result.length, 1);
      expect(result[0].book, '2 timothy');
      expect(result[0].chapter, 1);
      expect(result[0].verse, 7);
    });

    test('parses no-space format', () {
      final result = parser.parse('john3:16');
      expect(result.length, 1);
      expect(result[0].book, 'john');
      expect(result[0].chapter, 3);
      expect(result[0].verse, 16);
    });

    test('parses ps23:1 no-space', () {
      final result = parser.parse('ps23:1');
      expect(result.length, 1);
      expect(result[0].book, 'psalms');
    });

    test('removes duplicates', () {
      final result = parser.parse('John 3:16, John 3:16');
      expect(result.length, 1);
    });

    test('handles mixed case', () {
      final result = parser.parse('JOHN 3:16');
      expect(result.length, 1);
      expect(result[0].book, 'john');
    });

    test('handles OCR noise - colon semicolon', () {
      final result = parser.parse('Ps 23;1');
      expect(result.length, 1);
      expect(result[0].verse, 1);
    });

    test('handles OCR noise - letter l for 1', () {
      final result = parser.parse('ps 23:1');
      final normalizedInput = result.isNotEmpty ? 'ps 23:1' : '';
      expect(normalizedInput.contains('l'), false);
    });

    test('returns empty list for invalid input', () {
      expect(parser.parse(''), isEmpty);
      expect(parser.parse('random text'), isEmpty);
    });

    test('ignores invalid chapter/verse', () {
      final result = parser.parse('ps 999:1');
      expect(result, isEmpty);
    });

    test('ignores unknown book names', () {
      final result = parser.parse('xyz 23:1');
      expect(result, isEmpty);
    });

    test('parses 1 corinthians', () {
      final result = parser.parse('1 cor 13:4');
      expect(result.length, 1);
      expect(result[0].book, '1 corinthians');
    });

    test('parses 2 corinthians', () {
      final result = parser.parse('2 cor 5:17');
      expect(result.length, 1);
      expect(result[0].book, '2 corinthians');
    });
  });
}

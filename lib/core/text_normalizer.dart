class TextNormalizer {
  static String normalize(String input) {
    var result = input;

    result = result.toLowerCase();

    result = result.replaceAll(RegExp(r'\s+'), ' ');

    result = result.replaceAll(RegExp(r'[;:](?=\d)'), ':');

    result = result.replaceAll(RegExp(r'\bl\b'), '1');

    result = result.replaceAll('=', '-');

    result = result.replaceAll(RegExp(r'[^\w\s\d:,\-\.]'), '');

    result = result.trim();

    return result;
  }
}

import 'dart:convert';

/// Word-count rules (locked for tests):
/// 1. totalChars: Unicode scalar count
/// 2. nonWhitespaceChars: without Unicode whitespace
/// 3. cjkChars: CJK Unified Ideographs ranges
/// 4. englishWords: Latin words split by whitespace/punctuation
/// 5. punctuation: Unicode punctuation
/// 6. lines: split by \n; empty text => 0; trailing content without \n counts as 1
/// 7. utf8Bytes: utf8.encode length
class WordCountResult {
  const WordCountResult({
    required this.totalChars,
    required this.nonWhitespaceChars,
    required this.cjkChars,
    required this.englishWords,
    required this.punctuation,
    required this.lines,
    required this.paragraphs,
    required this.utf8Bytes,
  });

  final int totalChars;
  final int nonWhitespaceChars;
  final int cjkChars;
  final int englishWords;
  final int punctuation;
  final int lines;
  final int paragraphs;
  final int utf8Bytes;
}

class WordCountService {
  WordCountResult count(String text) {
    if (text.isEmpty) {
      return const WordCountResult(
        totalChars: 0,
        nonWhitespaceChars: 0,
        cjkChars: 0,
        englishWords: 0,
        punctuation: 0,
        lines: 0,
        paragraphs: 0,
        utf8Bytes: 0,
      );
    }

    final runes = text.runes.toList();
    final totalChars = runes.length;
    var nonWhitespace = 0;
    var cjk = 0;
    var punct = 0;

    for (final r in runes) {
      final ch = String.fromCharCode(r);
      if (!_isWhitespace(r)) nonWhitespace++;
      if (_isCjk(r)) cjk++;
      if (_isPunctuation(ch)) punct++;
    }

    final englishWords = RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)?")
        .allMatches(text)
        .length;

    final lines = text.split('\n').length;
    final paragraphs = text
        .split(RegExp(r'\n\s*\n'))
        .where((p) => p.trim().isNotEmpty)
        .length;

    return WordCountResult(
      totalChars: totalChars,
      nonWhitespaceChars: nonWhitespace,
      cjkChars: cjk,
      englishWords: englishWords,
      punctuation: punct,
      lines: lines,
      paragraphs: paragraphs,
      utf8Bytes: utf8.encode(text).length,
    );
  }

  bool _isWhitespace(int r) {
    // Unicode whitespace-ish
    return r == 0x20 ||
        r == 0x09 ||
        r == 0x0A ||
        r == 0x0D ||
        r == 0x0C ||
        r == 0x0B ||
        (r >= 0x2000 && r <= 0x200A) ||
        r == 0x2028 ||
        r == 0x2029 ||
        r == 0x3000;
  }

  bool _isCjk(int r) {
    return (r >= 0x4E00 && r <= 0x9FFF) ||
        (r >= 0x3400 && r <= 0x4DBF) ||
        (r >= 0xF900 && r <= 0xFAFF);
  }

  bool _isPunctuation(String ch) {
    return RegExp(
      r'''[\p{P}]''',
      unicode: true,
    ).hasMatch(ch);
  }
}

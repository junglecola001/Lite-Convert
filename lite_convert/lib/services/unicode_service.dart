import 'dart:convert';

class UnicodeService {
  /// Character → code points, one line per scalar (rune-level, emoji-safe).
  String charsToCodePoints(String input) {
    if (input.isEmpty) return '';
    final buf = StringBuffer();
    for (final rune in input.runes) {
      final hex = rune.toRadixString(16).toUpperCase().padLeft(4, '0');
      buf.writeln('U+$hex');
    }
    return buf.toString().trimRight();
  }

  /// Accepts U+4F60, \u4F60, 4F60 — space/comma/newline separated.
  String codePointsToChars(String input) {
    if (input.trim().isEmpty) return '';
    final matches = RegExp(
      r'(?:U\+|\\u|\\U)?([0-9A-Fa-f]{4,6})',
    ).allMatches(input);
    final buf = StringBuffer();
    for (final m in matches) {
      final cp = int.parse(m.group(1)!, radix: 16);
      if (cp >= 0 && cp <= 0x10FFFF) {
        buf.writeCharCode(cp);
      }
    }
    return buf.toString();
  }

  String utf8BytesHex(String input) {
    final bytes = utf8.encode(input);
    return bytes
        .map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
        .join(' ');
  }
}

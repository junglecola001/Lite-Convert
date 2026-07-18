import 'dart:convert';

enum Base64Variant { standard, urlSafe }

class Base64Service {
  String encodeText(
    String input, {
    Base64Variant variant = Base64Variant.standard,
    bool mimeLineBreaks = false,
  }) {
    var out = base64Encode(utf8.encode(input));
    if (variant == Base64Variant.urlSafe) {
      out = out.replaceAll('+', '-').replaceAll('/', '_');
    }
    if (mimeLineBreaks) {
      final buf = StringBuffer();
      for (var i = 0; i < out.length; i += 76) {
        final end = (i + 76 < out.length) ? i + 76 : out.length;
        buf.writeln(out.substring(i, end));
      }
      return buf.toString().trimRight();
    }
    return out;
  }

  String decodeText(
    String input, {
    Base64Variant variant = Base64Variant.standard,
  }) {
    var normalized = input.replaceAll(RegExp(r'\s+'), '');
    if (variant == Base64Variant.urlSafe) {
      normalized = normalized.replaceAll('-', '+').replaceAll('_', '/');
    }
    final pad = normalized.length % 4;
    if (pad != 0) {
      normalized = normalized.padRight(normalized.length + (4 - pad), '=');
    }
    final bytes = base64Decode(normalized);
    return utf8.decode(bytes);
  }
}

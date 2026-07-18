import 'package:flutter_test/flutter_test.dart';
import 'package:lite_convert/services/radix_service.dart';
import 'package:lite_convert/services/word_count_service.dart';
import 'package:lite_convert/services/base64_service.dart';
import 'package:lite_convert/services/unicode_service.dart';

void main() {
  group('WordCountService', () {
    final service = WordCountService();

    test('sample Hello World + 你好世界', () {
      const text = 'Hello World\n你好，世界';
      final r = service.count(text);
      expect(r.englishWords, 2);
      expect(r.cjkChars, 4);
      expect(r.lines, 2);
      expect(r.totalChars, greaterThan(0));
      expect(r.utf8Bytes, greaterThan(r.totalChars));
    });

    test('empty', () {
      final r = service.count('');
      expect(r.lines, 0);
      expect(r.totalChars, 0);
    });
  });

  group('RadixService', () {
    final service = RadixService();

    test('255 to hex', () {
      final all = service.convertAll(input: '255', fromRadix: 10);
      expect(all[16], 'FF');
      expect(all[2], '11111111');
    });
  });

  group('Base64Service', () {
    final service = Base64Service();

    test('roundtrip', () {
      const src = '轻转 LiteConvert';
      final enc = service.encodeText(src);
      expect(service.decodeText(enc), src);
    });
  });

  group('UnicodeService', () {
    final service = UnicodeService();

    test('你 → U+4F60', () {
      expect(service.charsToCodePoints('你'), 'U+4F60');
      expect(service.codePointsToChars('U+4F60'), '你');
    });
  });
}

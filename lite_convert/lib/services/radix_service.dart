class RadixService {
  String convert({
    required String input,
    required int fromRadix,
    required int toRadix,
  }) {
    final cleaned = input.trim().replaceAll(RegExp(r'[\s_]'), '');
    if (cleaned.isEmpty) return '';
    final value = BigInt.parse(cleaned, radix: fromRadix);
    return value.toRadixString(toRadix).toUpperCase();
  }

  Map<int, String> convertAll({
    required String input,
    required int fromRadix,
  }) {
    final cleaned = input.trim().replaceAll(RegExp(r'[\s_]'), '');
    if (cleaned.isEmpty) {
      return {2: '', 8: '', 10: '', 16: ''};
    }
    final value = BigInt.parse(cleaned, radix: fromRadix);
    return {
      2: value.toRadixString(2),
      8: value.toRadixString(8),
      10: value.toRadixString(10),
      16: value.toRadixString(16).toUpperCase(),
    };
  }

  bool isValid(String input, int radix) {
    final cleaned = input.trim().replaceAll(RegExp(r'[\s_]'), '');
    if (cleaned.isEmpty) return true;
    try {
      BigInt.parse(cleaned, radix: radix);
      return true;
    } catch (_) {
      return false;
    }
  }
}

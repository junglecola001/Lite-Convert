import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lite_convert/app.dart';

void main() {
  testWidgets('app boots', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LiteConvertApp()));
    await tester.pump(const Duration(milliseconds: 100));
    // MaterialApp.router should mount without exception.
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
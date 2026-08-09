import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polytranslate_ai/app.dart';

void main() {
  testWidgets('PolyTranslate AI renders the splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PolyTranslateApp()));

    expect(find.text('PolyTranslate AI'), findsOneWidget);
  });
}

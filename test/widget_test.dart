import 'package:flutter_test/flutter_test.dart';

import 'package:sanj/main.dart';

void main() {
  testWidgets('sanJ app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SanJApp());
    // Verify app mounts without crash
    expect(find.text('sanJ'), findsWidgets);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qolqanat/app.dart';

void main() {
  testWidgets('App builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: QolqanatApp()));
    await tester.pump();
    expect(find.byType(QolqanatApp), findsOneWidget);
  });
}

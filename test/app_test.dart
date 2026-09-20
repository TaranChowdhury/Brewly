import 'package:flutter_test/flutter_test.dart';
import 'package:brewly/main.dart';

void main() {
  testWidgets('renders the brew library', (tester) async {
    await tester.pumpWidget(const BrewlyApp());

    expect(find.text('Good morning, Taran'), findsOneWidget);
    expect(find.text('Ethiopia — Aricha'), findsOneWidget);
    expect(find.text('NEW BREW'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:hiring_screener/main.dart';

void main() {
  testWidgets('Login buttons open the right home screen', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Continue as Company'));
    await tester.pumpAndSettle();
    expect(find.text('Company Home'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Candidate'));
    await tester.pumpAndSettle();
    expect(find.text('Candidate Home'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/theme.dart';

void main() {
  test('theme uses the design colours and text sizes', () {
    final t = AppTheme.light;
    expect(t.colorScheme.primary, AppColors.indigo);
    expect(t.colorScheme.secondary, AppColors.emerald);
    expect(t.scaffoldBackgroundColor, AppColors.surface);
    expect(t.textTheme.headlineMedium!.fontSize, 24);
    expect(t.textTheme.titleMedium!.fontSize, 18);
    expect(t.textTheme.bodyMedium!.fontSize, 14);
    expect(t.textTheme.bodySmall!.fontSize, 12);
  });

  testWidgets('a plain ElevatedButton picks up the theme', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: ElevatedButton(onPressed: () {}, child: const Text('Go')),
        ),
      ),
    ));

    final size = tester.getSize(find.byType(ElevatedButton));
    expect(size.height, 48);

    final material = tester.widget<Material>(find.descendant(
      of: find.byType(ElevatedButton),
      matching: find.byType(Material),
    ));
    expect(material.color, AppColors.indigo);
  });
}
